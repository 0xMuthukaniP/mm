#!/usr/bin/env bun
/**
 * Supabase CLI downloader
 * Downloads the appropriate Supabase CLI binary for the current platform
 */

import { spawn } from "child_process";
import { existsSync, promises as fsPromises, mkdirSync } from "fs";
import { arch, homedir, platform } from "os";
import { join } from "path";

// Define supported platform types
type SupportedPlatform = "darwin" | "linux" | "win32";
type SupportedArch = "arm64" | "x64";

// Current version of Supabase CLI to download
const SUPABASE_CLI_VERSION = "2.22.6";

// Function to check if platform is supported
function isSupportedPlatform(platform: string): platform is SupportedPlatform {
    return platform === "darwin" || platform === "linux" || platform === "win32";
}

// Function to check if architecture is supported
function isSupportedArch(arch: string): arch is SupportedArch {
    return arch === "arm64" || arch === "x64";
}

// Helper function to execute a command
async function execCommand(command: string, args: string[]): Promise<void> {
    return new Promise((resolve, reject) => {
        const proc = spawn(command, args, { stdio: 'inherit' });

        proc.on('close', (code) => {
            if (code === 0) {
                resolve();
            } else {
                reject(new Error(`Command "${command} ${args.join(' ')}" failed with exit code ${code}`));
            }
        });

        proc.on('error', (err) => {
            reject(err);
        });
    });
}

async function main() {
    // Get the current platform and architecture
    const currentPlatform = platform();
    const currentArch = arch();

    // Check if the current platform and architecture are supported
    if (!isSupportedPlatform(currentPlatform) || !isSupportedArch(currentArch)) {
        console.error(`Error: Unsupported platform or architecture: ${currentPlatform} ${currentArch}`);
        console.error("Supported combinations:");
        console.error("- darwin arm64");
        console.error("- darwin x64");
        console.error("- linux x64");
        console.error("- windows x64");
        process.exit(1);
    }

    // Initialize variables with defaults
    let fileName = "";
    let archiveFormat: 'tar.gz' | 'none' = 'none';
    let extractedBinaryName = 'supabase';

    // Determine file name based on platform and architecture
    if (currentPlatform === "darwin") {
        if (currentArch === "arm64") {
            fileName = "supabase_darwin_arm64.tar.gz";
            archiveFormat = 'tar.gz';
        } else {
            fileName = "supabase_darwin_amd64.tar.gz";
            archiveFormat = 'tar.gz';
        }
    } else if (currentPlatform === "linux") {
        if (currentArch === "arm64") {
            fileName = "supabase_2.22.6_linux_arm64.deb";
            // Handling .deb files would require additional logic
            console.error("Linux arm64 .deb format not yet supported by this script");
            process.exit(1);
        } else {
            fileName = "supabase_2.22.6_linux_amd64.deb";
            // Handling .deb files would require additional logic
            console.error("Linux amd64 .deb format not yet supported by this script");
            process.exit(1);
        }
    } else if (currentPlatform === "win32") {
        fileName = "supabase_windows_amd64.exe";
        extractedBinaryName = 'supabase.exe';
    }

    // Verify filename was set
    if (!fileName) {
        console.error(`Error: Could not determine filename for ${currentPlatform} ${currentArch}`);
        process.exit(1);
    }

    // Construct download URL
    const downloadUrl = `https://github.com/supabase/cli/releases/download/v${SUPABASE_CLI_VERSION}/${fileName}`;

    // Use ~/.bin directory for storing the binary
    const binDir = join(homedir(), ".bin");
    const downloadPath = join(binDir, fileName);
    const binaryPath = join(binDir, extractedBinaryName);

    // Create bin directory if it doesn't exist
    if (!existsSync(binDir)) {
        console.log(`Creating directory: ${binDir}`);
        mkdirSync(binDir, { recursive: true });
    }

    // Check if binary already exists
    if (existsSync(binaryPath)) {
        console.log(`Supabase CLI binary already exists at ${binaryPath}`);

        // Make it executable
        if (currentPlatform !== "win32") {
            await execCommand("chmod", ["+x", binaryPath]);
        }

        console.log("Done!");
        return;
    }

    // Download the binary
    console.log(`Downloading Supabase CLI v${SUPABASE_CLI_VERSION} for ${currentPlatform} ${currentArch}...`);
    console.log(`URL: ${downloadUrl}`);

    try {
        const response = await fetch(downloadUrl);

        if (!response.ok) {
            throw new Error(`Failed to download: ${response.status} ${response.statusText}`);
        }

        const buffer = await response.arrayBuffer();
        await fsPromises.writeFile(downloadPath, Buffer.from(buffer));

        console.log(`Downloaded to ${downloadPath}`);

        // Extract if it's an archive
        if (archiveFormat === 'tar.gz') {
            console.log('Extracting tar.gz archive...');

            // Extract the tar.gz file
            await execCommand('tar', ['-xzf', downloadPath, '-C', binDir]);

            // Clean up the archive file
            await fsPromises.unlink(downloadPath);

            console.log('Extraction complete');
        }

        // Make it executable on Unix platforms
        if (currentPlatform !== "win32") {
            await execCommand("chmod", ["+x", binaryPath]);
        }

        console.log(`Successfully installed Supabase CLI to ${binaryPath}`);
    } catch (error) {
        console.error("Error downloading Supabase CLI:", error);
        process.exit(1);
    }
}

main(); 