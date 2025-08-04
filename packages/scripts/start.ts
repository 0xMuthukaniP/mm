#!/usr/bin/env bun

import { ChildProcess, spawn } from "child_process";
import { existsSync } from "fs";
import { dirname, join } from "path";
import { fileURLToPath } from "url";

// Get directory paths
const __dirname = dirname(fileURLToPath(import.meta.url));
const rootDir = join(__dirname, "../..");

// Package interface
interface Package {
    name: string;
    path: string;
    command?: string;
}

// Define packages to build (excluding task-scheduler)
const packagesToBuild: Package[] = [
    { name: "SHARED", path: "packages/shared" },
    { name: "RUNNER", path: "packages/task-runner" },
    { name: "SDK", path: "packages/sdk" },
    { name: "APP", path: "packages/app" }
];

// Services to start after build
const servicesToStart: Package[] = [
    { name: "APP", path: "packages/app", command: "start" },
    { name: "TASK-SCHEDULER", path: "packages/task-scheduler", command: "dev" } // Run with 'bun --hot' directly
];

// Function to build a package
function buildPackage(packageInfo: Package): Promise<void> {
    const { name, path } = packageInfo;
    const fullPath = join(rootDir, path);

    if (!existsSync(fullPath)) {
        console.error(`[${name}] Error: Directory ${path} does not exist.`);
        return Promise.reject(new Error(`Directory ${path} does not exist.`));
    }

    return new Promise<void>((resolve, reject) => {
        console.log(`[${name}] Building...`);

        const process = spawn("bun", ["run", "build"], {
            cwd: fullPath,
            shell: true,
            stdio: "inherit"
        });

        process.on("close", (code) => {
            if (code === 0) {
                console.log(`[${name}] Build successful.`);
                resolve();
            } else {
                const error = new Error(`Build failed with code ${code}.`);
                console.error(`[${name}] ${error.message}`);
                reject(error);
            }
        });

        process.on("error", (error) => {
            console.error(`[${name}] Failed to start build: ${error.message}`);
            reject(error);
        });
    });
}

// Function to start a service
function startService(serviceInfo: Package): ChildProcess {
    const { name, path, command = "start" } = serviceInfo;
    const fullPath = join(rootDir, path);

    if (!existsSync(fullPath)) {
        console.error(`[${name}] Error: Directory ${path} does not exist.`);
        throw new Error(`Directory ${path} does not exist.`);
    }

    console.log(`[${name}] Starting...`);

    const process = spawn("bun", ["run", command], {
        cwd: fullPath,
        shell: true,
        stdio: "inherit"
    });

    process.on("close", (code) => {
        console.log(`[${name}] Process exited with code ${code}`);
        if (code !== 0 && code !== null) {
            console.error(`[${name}] Service crashed. Check logs above.`);
        }
    });

    process.on("error", (error) => {
        console.error(`[${name}] Failed to start: ${error.message}`);
    });

    return process;
}

// Main function
async function main() {
    try {
        console.log("🔨 Building all packages in parallel...");

        // Build all packages in parallel
        await Promise.all(packagesToBuild.map(buildPackage));

        console.log("✅ All packages built successfully.\n");
        console.log("🚀 Starting services in parallel...");

        // Start all services in parallel
        const processes = servicesToStart.map(startService);

        // Handle graceful shutdown
        process.on("SIGINT", () => {
            console.log("\n👋 Shutting down all services...");
            processes.forEach(p => p.kill("SIGINT"));
            console.log("✅ All services stopped.");
            process.exit(0);
        });

        console.log("✅ All services started. Press Ctrl+C to stop.\n");
    } catch (error) {
        console.error(`❌ Error: ${error instanceof Error ? error.message : String(error)}`);
        process.exit(1);
    }
}

// Run the main function
main(); 