import Foundation
import PackagePlugin

/// Package the native resolver beside the host. Only the compiler reads the
/// pinned dependency cache. No compiler or network is needed at runtime.
@main
struct BuildThemeEngine: BuildToolPlugin {
    func createBuildCommands(context: PluginContext, target: Target) throws -> [Command] {
        let root = context.package.directoryURL.appendingPathComponent("ThemeEngine")
        let output = context.pluginWorkDirectoryURL.appendingPathComponent("ferro-theme-host")
        let environment = ProcessInfo.processInfo.environment
        let compiler = environment["FERRO_BIN"] ?? "ferro"
        var buildEnvironment = ["HOME": FileManager.default.homeDirectoryForCurrentUser.path]
        buildEnvironment["FERRO_PKG_CACHE"] = environment["FERRO_PKG_CACHE"]
        return [.buildCommand(
            displayName: "Build @ferro/theme@2 host adapter",
            executable: URL(fileURLWithPath: "/usr/bin/env"),
            arguments: [compiler, "build", root.path, "-o", output.path],
            environment: buildEnvironment,
            inputFiles: ["workspace.ferro", "package.ferro", "package.lock", "main.ferro"]
                .map { root.appendingPathComponent($0) },
            outputFiles: [output]
        )]
    }
}
