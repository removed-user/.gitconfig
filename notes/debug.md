# Environment Variables for Debugging
### `GIT_TRACE=1`
Prints general execution logs, showing every sub-command and hook Git invokes behind the scenes.

### `GIT_TRACE_PACKET=1`
Dumps raw network packet headers sent between your machine and the remote server.

### `GIT_CURL_VERBOSE=1`
Shows full HTTP/HTTPS headers, SSL/TLS handshakes, and authentication details for HTTPS remotes.

### `GIT_TRACE_PERFORMANCE=1`
Logs timestamps and execution durations for individual Git operations to pinpoint bottlenecks.

### `GIT_TRACE2=1`
Enables Git's newer structured tracing framework for advanced diagnostics, such as inspecting process ancestry or configuration scopes.
