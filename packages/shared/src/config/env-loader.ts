import dotenv from 'dotenv';
import * as fs from 'fs';
import * as path from 'path';

/**
 * Loads environment variables from .env files with flexible path resolution
 * Tries multiple common paths to handle different working directories
 */
export function loadEnvironmentVariables(prefix: string = 'ENV'): boolean {
  const envPaths = [
    path.resolve(process.cwd(), '../../.env'), // When running from packages/package-name
    path.resolve(process.cwd(), '.env'), // When running from project root
    path.resolve(__dirname, '../../../.env'), // Alternative path using __dirname
    path.resolve(__dirname, '../../../../.env'), // For deeply nested files
  ];

  for (const envPath of envPaths) {
    if (fs.existsSync(envPath)) {
      console.log(`${prefix}: Loading environment variables from: ${envPath}`);
      dotenv.config({ path: envPath });
      return true;
    }
  }

  console.warn(`${prefix}: No .env file found in expected locations:`, envPaths);
  return false;
}

/**
 * Validates that required environment variables are set
 */
export function validateEnvironmentVariables(required: string[], prefix: string = 'ENV'): void {
  const missing = required.filter(key => !process.env[key]);
  
  if (missing.length > 0) {
    throw new Error(`${prefix}: Missing required environment variables: ${missing.join(', ')}`);
  }
}

/**
 * Gets environment variable with default value and optional validation
 */
export function getEnvVar(key: string, defaultValue?: string, required: boolean = false): string {
  const value = process.env[key] || defaultValue;
  
  if (required && !value) {
    throw new Error(`Required environment variable ${key} is not set`);
  }
  
  return value || '';
}

/**
 * Gets environment variable as number with default value
 */
export function getEnvNumber(key: string, defaultValue: number): number {
  const value = process.env[key];
  
  if (!value) {
    return defaultValue;
  }
  
  const parsed = parseInt(value, 10);
  
  if (isNaN(parsed)) {
    console.warn(`Environment variable ${key} is not a valid number, using default: ${defaultValue}`);
    return defaultValue;
  }
  
  return parsed;
}

/**
 * Gets environment variable as boolean with default value
 */
export function getEnvBoolean(key: string, defaultValue: boolean): boolean {
  const value = process.env[key];
  
  if (!value) {
    return defaultValue;
  }
  
  return value.toLowerCase() === 'true' || value === '1';
}