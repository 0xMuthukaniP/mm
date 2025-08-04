#!/usr/bin/env bun
/**
 * Supabase CLI runner
 * This script runs the platform-specific Supabase CLI binary
 * Currently supports macOS ARM64, macOS x64, Linux x64, and Windows x64 architectures
 */

import { spawnSync } from "child_process";
import { existsSync } from "fs";
import { arch, homedir, platform } from "os";
import { join, resolve } from "path";

// Define supported platform types
type SupportedPlatform = "darwin" | "linux" | "win32";
type SupportedArch = "arm64" | "x64";

// Function to check if platform is supported
function isSupportedPlatform(platform: string): platform is SupportedPlatform {
    return platform === "darwin" || platform === "linux" || platform === "win32";
}

// Function to check if architecture is supported
function isSupportedArch(arch: string): arch is SupportedArch {
    return arch === "arm64" || arch === "x64";
}

// Get the current platform and architecture
const currentPlatform = platform();
const currentArch = arch();

// Check if the current platform and architecture are supported
if (!isSupportedPlatform(currentPlatform) ||
    !isSupportedArch(currentArch)) {
    console.error(`Error: Unsupported platform or architecture: ${currentPlatform} ${currentArch}`);
    console.error("Supported combinations:");
    console.error("- darwin arm64");
    console.error("- darwin x64");
    console.error("- linux x64");
    console.error("- windows x64");
    process.exit(1);
}

// Simple binary name based on platform
let binaryName = "supabase";
if (currentPlatform === "win32") {
    binaryName = "supabase.exe";
}

// Path to the binary in user's home directory
const binaryPath = join(homedir(), ".bin", binaryName);

// Check if the binary exists, download if it doesn't
if (!existsSync(binaryPath)) {
    console.log(`Supabase CLI binary not found at ${binaryPath}`);
    console.log("Downloading Supabase CLI...");

    // Path to the download script
    const downloadScriptPath = resolve(__dirname, "download-supabase.ts");

    // Run the download script
    try {
        const downloadResult = spawnSync("bun", [downloadScriptPath], {
            stdio: "inherit",
            env: process.env
        });

        if (downloadResult.status !== 0) {
            console.error("Failed to download Supabase CLI");
            process.exit(1);
        }

        // Check again if the binary exists after download
        if (!existsSync(binaryPath)) {
            console.error(`Error: Supabase CLI binary still not found at ${binaryPath} after download`);
            process.exit(1);
        }

        console.log("Download complete, continuing with execution");
    } catch (error) {
        console.error("Error downloading Supabase CLI:", error);
        process.exit(1);
    }
}

// Get all arguments after the script name
const args = process.argv.slice(2);

try {
    // Run the binary with the provided arguments
    const result = spawnSync(binaryPath, args, {
        stdio: "inherit", // Inherit all stdio streams to pass through to parent process
        env: process.env
    });

    // Forward the exit code
    process.exit(result.status ?? 0);
} catch (error) {
    console.error("Failed to execute Supabase CLI:", error);
    process.exit(1);
} 