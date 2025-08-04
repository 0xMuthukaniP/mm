#!/usr/bin/env bun

import { spawn } from "child_process";
import { dirname, join } from "path";
import { fileURLToPath } from "url";

const __dirname = dirname(fileURLToPath(import.meta.url));
const rootDir = join(__dirname, "../..");

const packages = [
    { name: "APP", path: "packages/app" },
    { name: "SDK", path: "packages/sdk" },
    { name: "TASK-RUNNER", path: "packages/task-runner" },
    { name: "TASK-SCHEDULER", path: "packages/task-scheduler" },
    { name: "SHARED", path: "packages/shared" }
];

// Function to run a command in a specific directory
function runCommand(packageInfo: { name: string; path: string }) {
    const { name, path } = packageInfo;

    console.log(`[${name}] Starting...`);

    const process = spawn("bun", ["run", "dev"], {
        cwd: join(rootDir, path),
        shell: true,
        stdio: "pipe"
    });

    process.stdout.on("data", (data) => {
        const lines = data.toString().trim().split("\n");
        lines.forEach((line: string) => {
            console.log(`[${name}] ${line}`);
        });
    });

    process.stderr.on("data", (data) => {
        const lines = data.toString().trim().split("\n");
        lines.forEach((line: string) => {
            console.error(`[${name}] ${line}`);
        });
    });

    process.on("close", (code) => {
        console.log(`[${name}] Process exited with code ${code}`);
    });

    return process;
}

// Start all processes
const processes = packages.map(runCommand);

// Handle script termination
process.on("SIGINT", () => {
    console.log("Shutting down all processes...");
    processes.forEach(p => p.kill("SIGINT"));
    process.exit(0);
});

console.log("All dev servers started. Press Ctrl+C to stop."); 