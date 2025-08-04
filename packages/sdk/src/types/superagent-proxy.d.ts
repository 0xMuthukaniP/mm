declare module 'superagent-proxy' {

    function superagentProxy(superagent: any): any;

    export = superagentProxy;
}

// Extend the Request interface in superagent
declare module 'superagent' {
    interface Request {
        proxy(proxyUrl: string): this;
    }
} 