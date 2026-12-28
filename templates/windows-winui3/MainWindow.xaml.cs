using System;
using System.Diagnostics;
using System.IO;
using System.Text.Json;
using System.Text.Json.Serialization;
using System.Threading;
using System.Threading.Tasks;
using Microsoft.UI.Dispatching;
using Microsoft.UI.Xaml;
using Microsoft.UI.Xaml.Controls;

namespace FerroPluggerWinUI;

// Strictly typed stdio_ndjson wire contracts matching src/plugger/layers/stdio_ndjson.ferro.
public sealed record FerroBridgeEvent(
    [property: JsonPropertyName("kind")] string Kind,
    [property: JsonPropertyName("title")] string? Title,
    [property: JsonPropertyName("width")] int? Width,
    [property: JsonPropertyName("height")] int? Height,
    [property: JsonPropertyName("html")] string? Html,
    [property: JsonPropertyName("script")] string? Script,
    [property: JsonPropertyName("ok")] bool? Ok,
    [property: JsonPropertyName("tck_passed")] int? TckPassed,
    [property: JsonPropertyName("tck_failed")] int? TckFailed
);

public sealed record FerroBridgeCommand(
    [property: JsonPropertyName("op")] string Op,
    [property: JsonPropertyName("html")] string? Html = null,
    [property: JsonPropertyName("script")] string? Script = null
);

public sealed class MainWindow : Window
{
    private const string ContractId = "@ferro/shell@1";
    private const string TargetTriple = "windows-x86_64";
    private const string BackendId = "windows-winui3";

    private readonly WebView2 _webView = new();
    private readonly TextBlock _tckStatus = new() { Text = "TCK: Not run" };
    private readonly TextBlock _bridgeStatus = new() { Text = "Standby" };
    private readonly CancellationTokenSource _cts = new();

    private Process? _bridgeProc;
    private StreamWriter? _stdin;

    public MainWindow()
    {
        Title = "Ferro Plugger Shell";
        Content = BuildLayout();
        Closed += (_, _) => ShutdownBridge();
        _ = StartBridgeAsync();
    }

    private UIElement BuildLayout()
    {
        var root = new Grid();
        root.RowDefinitions.Add(new RowDefinition { Height = GridLength.Auto });
        root.RowDefinitions.Add(new RowDefinition { Height = new GridLength(1, GridUnitType.Star) });

        var bar = new CommandBar { DefaultLabelPosition = CommandBarDefaultLabelPosition.Right };
        var reloadBtn = new AppBarButton { Label = "Reload", Icon = new SymbolIcon(Symbol.Refresh) };
        reloadBtn.Click += (_, _) => SendCommand(new FerroBridgeCommand("reload"));
        var tckBtn = new AppBarButton { Label = "Run TCK", Icon = new SymbolIcon(Symbol.Accept) };
        tckBtn.Click += (_, _) => SendCommand(new FerroBridgeCommand("tck"));
        bar.PrimaryCommands.Add(reloadBtn);
        bar.PrimaryCommands.Add(tckBtn);
        Grid.SetRow(bar, 0);

        var split = new SplitView
        {
            DisplayMode = SplitViewDisplayMode.Inline,
            IsPaneOpen = true,
            OpenPaneLength = 250,
            Pane = BuildSidebar(),
            Content = _webView,
        };
        Grid.SetRow(split, 1);

        root.Children.Add(bar);
        root.Children.Add(split);
        return root;
    }

    private UIElement BuildSidebar()
    {
        var stack = new StackPanel { Padding = new Thickness(16), Spacing = 10 };
        stack.Children.Add(new TextBlock { Text = "Runtime", Style = Application.Current.Resources["BodyStrongTextBlockStyle"] as Style });
        stack.Children.Add(new TextBlock { Text = $"Contract: {ContractId}" });
        stack.Children.Add(new TextBlock { Text = $"Target: {TargetTriple}" });
        stack.Children.Add(new TextBlock { Text = $"Backend: {BackendId}" });
        stack.Children.Add(_bridgeStatus);
        stack.Children.Add(_tckStatus);
        return stack;
    }

    private async Task StartBridgeAsync()
    {
        await _webView.EnsureCoreWebView2Async();
        var binPath = Environment.GetEnvironmentVariable("FERRO_PLUGGER_SHELL_BIN")
            ?? Path.Combine(AppContext.BaseDirectory, "hello_shell_bridge.exe");

        if (!File.Exists(binPath))
        {
            _bridgeStatus.Text = "Binary Missing";
            _webView.NavigateToString(DefaultPosterHtml);
            return;
        }

        var psi = new ProcessStartInfo(binPath)
        {
            UseShellExecute = false,
            CreateNoWindow = true,
            RedirectStandardInput = true,
            RedirectStandardOutput = true,
        };
        _bridgeProc = Process.Start(psi);
        if (_bridgeProc is null) return;

        _stdin = _bridgeProc.StandardInput;
        _bridgeStatus.Text = "Connected";
        _ = Task.Run(() => ReadLoopAsync(_bridgeProc.StandardOutput, _cts.Token));
    }

    private async Task ReadLoopAsync(StreamReader reader, CancellationToken ct)
    {
        while (!ct.IsCancellationRequested)
        {
            var line = await reader.ReadLineAsync(ct).ConfigureAwait(false);
            if (line is null) break;
            var ev = JsonSerializer.Deserialize<FerroBridgeEvent>(line);
            if (ev is null) continue;
            DispatcherQueue.TryEnqueue(DispatcherQueuePriority.Normal, () => HandleEvent(ev));
        }
    }

    private void HandleEvent(FerroBridgeEvent ev)
    {
        switch (ev.Kind)
        {
            case "open":
                if (!string.IsNullOrEmpty(ev.Title)) Title = ev.Title;
                if (!string.IsNullOrEmpty(ev.Html)) _webView.NavigateToString(ev.Html);
                break;
            case "navigate":
                if (!string.IsNullOrEmpty(ev.Html)) _webView.NavigateToString(ev.Html);
                break;
            case "eval_js":
                if (!string.IsNullOrEmpty(ev.Script)) _ = _webView.ExecuteScriptAsync(ev.Script);
                break;
            case "tck":
                var passed = ev.TckPassed ?? 0;
                var failed = ev.TckFailed ?? 0;
                _tckStatus.Text = $"TCK: {passed} / {passed + failed} passed";
                break;
            case "closed":
                _bridgeStatus.Text = "Closed";
                break;
        }
    }

    private void SendCommand(FerroBridgeCommand cmd)
    {
        if (_stdin is null) return;
        _stdin.WriteLine(JsonSerializer.Serialize(cmd));
        _stdin.Flush();
    }

    private void ShutdownBridge()
    {
        SendCommand(new FerroBridgeCommand("close"));
        _cts.Cancel();
        if (_bridgeProc is { HasExited: false }) _bridgeProc.Kill(entireProcessTree: true);
    }

    private const string DefaultPosterHtml =
        "<!doctype html><html><body style='margin:0;height:100vh;display:grid;place-items:center;background:#0f141e;color:#e6edf3;font:14px Segoe UI,sans-serif'>" +
        "<main style='padding:28px;border-radius:8px;background:#161d2b;border:1px solid #263248'>" +
        "<div style='color:#7dd3fc;font:12px Consolas,monospace'>Ferro Plugger · @ferro/shell@1 · windows-winui3</div>" +
        "<h2>WinUI 3 Shell Host Ready</h2><p>Set FERRO_PLUGGER_SHELL_BIN to a compiled Ferro NDJSON bridge binary.</p></main></body></html>";
}
