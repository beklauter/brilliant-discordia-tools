const vscode = require("vscode");
const fs = require("fs");
const path = require("path");
const crypto = require("crypto");

let folder;
let panel;
let running;
let since;
let starting = false;
let stopping = false;
let startAgain = false;
let crashed = false;
let exitCode;

const exists = (...parts) => fs.existsSync(path.join(folder.uri.fsPath, ...parts));
const isBot = event => event.execution.task.definition.type === "brilliant";
const config = () => vscode.workspace.getConfiguration("brilliant", folder.uri);

function updatePanel() {
    panel?.webview.postMessage({
        running: !!running, crashed, since,
        mainFile: config().get("mainFile"), autoRestart: config().get("autoRestart")
    });
}

function setRunning(execution) {
    running = execution;
    since = running && Date.now();
    vscode.commands.executeCommand("setContext", "brilliant.running", !!running);
    updatePanel();
}

async function start() {
    if (running || starting) return;
    const mainFile = config().get("mainFile");
    if (!exists(mainFile)) {
        const choose = "Choose Start File";
        const answer = await vscode.window.showErrorMessage(`Brilliant: The start file "${mainFile}" does not exist.`, choose);
        if (answer === choose) chooseMainFile();
        return;
    }

    starting = true;
    stopping = crashed = false;
    await vscode.workspace.saveAll(false);

    const file = ["luvit.exe", "luvit"].find(name => exists(name));
    const luvit = file ? path.join(folder.uri.fsPath, file) : "luvit";

    const task = new vscode.Task(
        { type: "brilliant" }, folder, "Bot", "Brilliant",
        new vscode.ProcessExecution(luvit, [mainFile], { cwd: folder.uri.fsPath })
    );
    task.presentationOptions = { clear: true, echo: false, showReuseMessage: false, panel: vscode.TaskPanelKind.Dedicated };
    try {
        await vscode.tasks.executeTask(task);
    } finally {
        starting = false;
    }
}

function stop() {
    startAgain = false;
    stopping = true;
    running?.terminate();
}

function restart() {
    if (!running) return start();
    stopping = startAgain = true;
    running.terminate();
}

function onEnd() {
    const again = startAgain;
    crashed = !again && exitCode !== undefined;
    startAgain = false;
    exitCode = undefined;
    setRunning(undefined);
    if (again) start();
}

function onSave(document) {
    const file = vscode.workspace.asRelativePath(document.uri, false);
    if (!file.endsWith(".lua") || file.startsWith("deps/") || !config().get("autoRestart")) return;
    if (running || crashed) restart();
}

function toggleAutoRestart() {
    return config().update("autoRestart", !config().get("autoRestart"), vscode.ConfigurationTarget.Global);
}

async function chooseMainFile() {
    const uris = await vscode.workspace.findFiles(new vscode.RelativePattern(folder, "**/*.lua"), "{deps,node_modules}/**");
    const files = uris.map(uri => path.relative(folder.uri.fsPath, uri.fsPath).replaceAll("\\", "/"));
    files.sort((a, b) => a.split("/").length - b.split("/").length || a.localeCompare(b));

    const file = await vscode.window.showQuickPick(files, { title: "Which file should luvit run?", placeHolder: config().get("mainFile") });
    if (file) await config().update("mainFile", file, vscode.ConfigurationTarget.WorkspaceFolder);
}

const commands = { start, stop, restart, toggleAutoRestart, chooseMainFile };

function showPanel(view, media) {
    panel = view;
    panel.onDidDispose(() => panel = undefined);
    panel.webview.options = { enableScripts: true, localResourceRoots: [] };
    panel.webview.onDidReceiveMessage(message => {
        if (message === "ready") updatePanel();
        else if (Object.hasOwn(commands, message)) commands[message]();
    });
    const nonce = crypto.randomBytes(16).toString("hex");
    panel.webview.html = fs.readFileSync(path.join(media, "panel.html"), "utf8").replaceAll("{{nonce}}", nonce);
}

exports.activate = context => {
    folder = vscode.workspace.workspaceFolders?.find(f => fs.existsSync(path.join(f.uri.fsPath, "deps/discordia/init.lua")));
    if (!folder) return;

    vscode.commands.executeCommand("setContext", "brilliant.project", true);
    setRunning(vscode.tasks.taskExecutions.find(e => e.task.definition.type === "brilliant"));

    context.subscriptions.push(
        vscode.window.registerWebviewViewProvider("brilliant.bot", {
            resolveWebviewView: view => showPanel(view, path.join(context.extensionPath, "media"))
        }),
        ...Object.entries(commands).map(([name, run]) => vscode.commands.registerCommand("brilliant." + name, () => run())),
        vscode.workspace.onDidChangeConfiguration(e => { if (e.affectsConfiguration("brilliant")) updatePanel(); }),
        vscode.tasks.onDidStartTask(e => { if (isBot(e)) setRunning(e.execution); }),
        vscode.tasks.onDidStartTaskProcess(e => { if (isBot(e) && stopping) e.execution.terminate(); }),
        vscode.tasks.onDidEndTaskProcess(e => { if (isBot(e)) exitCode = e.exitCode; }),
        vscode.tasks.onDidEndTask(e => { if (isBot(e)) onEnd(); }),
        vscode.workspace.onDidSaveTextDocument(onSave)
    );
};
