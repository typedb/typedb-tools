# This Source Code Form is subject to the terms of the Mozilla Public
# License, v. 2.0. If a copy of the MPL was not distributed with this
# file, You can obtain one at https://mozilla.org/MPL/2.0/.

# Windows runners stop a step's processes when it ends, so each step that needs the server starts it
$server = Get-ChildItem "$env:GITHUB_WORKSPACE\snapshots" -Recurse -Filter typedb_server_bin.exe
Start-Process -FilePath $server.FullName `
    -ArgumentList '--development-mode.enabled=true', '--server.http.enabled=false' `
    -RedirectStandardOutput "$env:GITHUB_WORKSPACE\typedb-server.out.log" `
    -RedirectStandardError "$env:GITHUB_WORKSPACE\typedb-server.err.log"
foreach ($i in 1..60) {
    try { (New-Object Net.Sockets.TcpClient('127.0.0.1', 1729)).Close(); return } catch { Start-Sleep -Seconds 1 }
}
throw "TypeDB server did not start listening on port 1729"
