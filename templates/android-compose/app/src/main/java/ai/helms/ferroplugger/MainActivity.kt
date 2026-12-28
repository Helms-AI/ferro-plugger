package ai.helms.ferroplugger

import android.os.Bundle
import android.webkit.WebView
import androidx.activity.ComponentActivity
import androidx.activity.compose.setContent
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material3.Button
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.material3.TopAppBar
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.viewinterop.AndroidView
import org.json.JSONObject

// Strictly typed stdio_ndjson wire contracts matching src/plugger/layers/stdio_ndjson.ferro.
data class FerroAndroidBridgeEvent(
    val kind: String,
    val title: String? = null,
    val html: String? = null,
    val script: String? = null,
    val ok: Boolean? = null,
    val tckPassed: Int? = null,
    val tckFailed: Int? = null,
) {
    companion object {
        fun parse(line: String): FerroAndroidBridgeEvent? = runCatching {
            val obj = JSONObject(line)
            FerroAndroidBridgeEvent(
                kind = obj.getString("kind"),
                title = obj.optString("title").takeIf { it.isNotEmpty() },
                html = obj.optString("html").takeIf { it.isNotEmpty() },
                script = obj.optString("script").takeIf { it.isNotEmpty() },
                ok = if (obj.has("ok")) obj.getBoolean("ok") else null,
                tckPassed = if (obj.has("tck_passed")) obj.getInt("tck_passed") else null,
                tckFailed = if (obj.has("tck_failed")) obj.getInt("tck_failed") else null,
            )
        }.getOrNull()
    }
}

data class FerroAndroidBridgeCommand(
    val op: String,
    val html: String? = null,
    val script: String? = null,
) {
    fun toNdjsonLine(): String {
        val obj = JSONObject().put("op", op)
        if (html != null) obj.put("html", html)
        if (script != null) obj.put("script", script)
        return obj.toString() + "\n"
    }
}

class MainActivity : ComponentActivity() {
    private var titleText by mutableStateOf("Ferro Plugger Android")
    private var htmlDoc by mutableStateOf(DEFAULT_POSTER_HTML)
    private var htmlRev by mutableIntStateOf(0)
    private var tckStatus by mutableStateOf("TCK: Not run")

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        setContent {
            MaterialTheme {
                FerroAndroidShellScreen(
                    title = titleText,
                    html = htmlDoc,
                    htmlRev = htmlRev,
                    tckStatus = tckStatus,
                    onRunTck = {
                        val cmdLine = FerroAndroidBridgeCommand(op = "tck").toNdjsonLine()
                        dispatchToFerroBridge(cmdLine)
                    },
                )
            }
        }
    }

    fun ingestNdjsonLine(line: String) {
        val ev = FerroAndroidBridgeEvent.parse(line) ?: return
        when (ev.kind) {
            "open" -> {
                ev.title?.let { titleText = it }
                ev.html?.let { htmlDoc = it; htmlRev += 1 }
            }
            "navigate" -> ev.html?.let { htmlDoc = it; htmlRev += 1 }
            "tck" -> {
                val p = ev.tckPassed ?: 0
                val f = ev.tckFailed ?: 0
                tckStatus = "TCK: $p / ${p + f} passed"
            }
        }
    }

    private fun dispatchToFerroBridge(ndjsonCommandLine: String) {
        // Wire to compiled ARM64 Ferro NDJSON bridge subprocess or JNI binding.
        check(ndjsonCommandLine.isNotEmpty())
    }

    companion object {
        private const val DEFAULT_POSTER_HTML =
            "<!doctype html><html><body style='margin:0;height:100vh;display:grid;place-items:center;background:#0f141e;color:#e6edf3;font:15px sans-serif'>" +
            "<main style='padding:24px;border-radius:12px;background:#161d2b;border:1px solid #263248'>" +
            "<div style='color:#7dd3fc;font:12px monospace'>Ferro Plugger · @ferro/shell@1 · android-compose</div>" +
            "<h2>Android Compose Shell Ready</h2><p>Stream NDJSON bridge frames from your Ferro core.</p></main></body></html>"
    }
}

@OptIn(ExperimentalMaterial3Api::class)
@Composable
private fun FerroAndroidShellScreen(
    title: String,
    html: String,
    htmlRev: Int,
    tckStatus: String,
    onRunTck: () -> Unit,
) {
    Scaffold(
        topBar = {
            TopAppBar(
                title = { Text(title) },
                actions = {
                    Button(onClick = onRunTck) {
                        Text("Run TCK")
                    }
                },
            )
        },
    ) { padding ->
        Column(modifier = Modifier.fillMaxSize().padding(padding)) {
            Text(
                text = "@ferro/shell@1 · android-arm64 · $tckStatus",
                style = MaterialTheme.typography.labelMedium,
            )
            AndroidView(
                modifier = Modifier.fillMaxSize(),
                factory = { ctx ->
                    WebView(ctx).apply {
                        settings.javaScriptEnabled = true
                        loadDataWithBaseURL(null, html, "text/html", "utf-8", null)
                    }
                },
                update = { view ->
                    if (view.tag != htmlRev) {
                        view.tag = htmlRev
                        view.loadDataWithBaseURL(null, html, "text/html", "utf-8", null)
                    }
                },
            )
        }
    }
}
