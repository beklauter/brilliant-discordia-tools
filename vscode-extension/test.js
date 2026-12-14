const fs = require("fs"), path = require("path"), os = require("os"), cp = require("child_process"), assert = require("assert");
const wait = ms => new Promise(r => setTimeout(r, ms));

exports.run = async () => {
    const vscode = require("vscode");
    const dir = vscode.workspace.workspaceFolders[0].uri.fsPath;
    const result = [];
    const starts = () => { try { return fs.readFileSync(path.join(dir, "ran.txt"), "utf8").trim().split("\n"); } catch { return []; } };
    const alive = () => starts().filter(pid => { try { process.kill(+pid, 0); return true; } catch { return false; } }).length;
    const run = async (command, ms = 3000) => { await vscode.commands.executeCommand("brilliant." + command); await wait(ms); };
    const save = async (file, text) => {
        const doc = await vscode.workspace.openTextDocument(path.join(dir, file));
        const editor = await vscode.window.showTextDocument(doc);
        await editor.edit(e => e.replace(new vscode.Range(0, 0, doc.lineCount, 0), text));
        await doc.save();
        await wait(3000);
    };
    const check = (name, wantStarts, wantAlive) => {
        const ok = (wantStarts === null || starts().length === wantStarts) && alive() === wantAlive;
        result.push(`${ok ? "ok    " : "FEHLER"} ${name}: ${starts().length} Starts, ${alive()} laufen (erwartet ${wantStarts ?? "egal"}, ${wantAlive})`);
    };
    const bot = fs.readFileSync(path.join(dir, "main.lua"), "utf8");

    try {
        await wait(3000);
        check("nach dem Öffnen läuft nichts", 0, 0);
        run("start", 0); await run("start", 5000);
        check("Doppelklick auf Start", 1, 1);
        await save("core/x.lua", "return 2");
        check("Speichern ohne Auto-Neustart", 1, 1);
        await run("restart");
        check("Neu starten", 2, 1);
        await run("toggleAutoRestart", 500);
        await save("core/x.lua", "return 3");
        check("Speichern mit Auto-Neustart", 3, 1);
        await save("deps/discordia/init.lua", "return 2");
        check("Speichern in deps", 3, 1);
        await save("main.lua", "local = kaputt");
        check("Syntaxfehler", 3, 0);
        await save("main.lua", bot);
        await wait(5000);
        check("Fehler behoben und gespeichert", 4, 1);
        await run("stop");
        check("Stoppen", 4, 0);
        await save("core/x.lua", "return 4");
        check("Speichern nach dem Stoppen", 4, 0);
        const config = vscode.workspace.getConfiguration("brilliant", vscode.workspace.workspaceFolders[0].uri);
        fs.renameSync(path.join(dir, "main.lua"), path.join(dir, "core/bot.lua"));
        run("start", 0); await wait(3000);
        check("Startdatei fehlt", 4, 0);
        await config.update("mainFile", "core/bot.lua", vscode.ConfigurationTarget.WorkspaceFolder);
        await run("start", 5000);
        check("Andere Startdatei", 5, 1);
        await run("stop");

        const luvit = fs.readdirSync(dir).find(f => f.startsWith("luvit"));
        fs.renameSync(path.join(dir, luvit), path.join(dir, "weg"));
        await run("start");
        check("luvit fehlt", 5, 0);
        fs.renameSync(path.join(dir, "weg"), path.join(dir, luvit));
        await run("start", 5000);
        check("luvit wieder da", 6, 1);
        await run("stop");
        run("start", 0); await wait(60); await run("stop", 7000);
        check("Stoppen direkt nach dem Start", null, 0);
    } catch (e) { result.push("FEHLER " + e.stack); }
    fs.writeFileSync(path.join(dir, "result.txt"), result.join("\n"));
};

if (require.main === module) {
    const [luvit, code] = process.argv.slice(2);
    assert(luvit && code, "Aufruf: node vscode-extension/test.js <luvit.exe> <Code.exe>");
    const tmp = fs.mkdtempSync(path.join(os.tmpdir(), "discordia test "));
    const dir = path.join(tmp, "bot");
    for (const d of ["core", "deps/discordia"]) fs.mkdirSync(path.join(dir, d), { recursive: true });
    fs.copyFileSync(luvit, path.join(dir, path.basename(luvit)));
    fs.writeFileSync(path.join(dir, "core/x.lua"), "return 1");
    fs.writeFileSync(path.join(dir, "deps/discordia/init.lua"), "return 1");
    fs.writeFileSync(path.join(dir, "main.lua"), 'local f = io.open("ran.txt", "a")\nf:write(require("uv").os_getpid(), "\\n")\nf:close()\nprint("Dummy-Bot läuft")\nrequire("timer").setInterval(1000, function() end)\n');
    cp.spawnSync(code, [dir, `--user-data-dir=${tmp}/user`, `--extensions-dir=${tmp}/ext`, "--disable-workspace-trust",
        "--skip-welcome", "--skip-release-notes", "--disable-updates", `--extensionDevelopmentPath=${__dirname}`, `--extensionTestsPath=${__filename}`]);
    const result = fs.existsSync(path.join(dir, "result.txt")) ? fs.readFileSync(path.join(dir, "result.txt"), "utf8") : "FEHLER kein Ergebnis";
    console.log(result);
    fs.rmSync(tmp, { recursive: true, force: true, maxRetries: 10, retryDelay: 500 });
    process.exit(result.includes("FEHLER") ? 1 : 0);
}
