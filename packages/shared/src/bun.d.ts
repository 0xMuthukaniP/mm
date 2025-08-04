// Type declarations for Bun's built-in modules
declare module 'bun:test' {
    export function expect(actual: any): {
        toBe(expected: any): void;
        toEqual(expected: any): void;
        toBeDefined(): void;
        toBeUndefined(): void;
        toBeTruthy(): void;
        toBeFalsy(): void;
        toBeNull(): void;
        toBeNaN(): void;
        toBeGreaterThan(expected: number): void;
        toBeGreaterThanOrEqual(expected: number): void;
        toBeLessThan(expected: number): void;
        toBeLessThanOrEqual(expected: number): void;
        toBeInstanceOf(expected: any): void;
        toContain(expected: any): void;
        toThrow(expected?: any): void;
        not: any;
    };

    export function describe(name: string, fn: () => void): void;
    export function test(name: string, fn: () => void | Promise<void>): void;
    export function beforeAll(fn: () => void | Promise<void>): void;
    export function afterAll(fn: () => void | Promise<void>): void;
    export function beforeEach(fn: () => void | Promise<void>): void;
    export function afterEach(fn: () => void | Promise<void>): void;
} 