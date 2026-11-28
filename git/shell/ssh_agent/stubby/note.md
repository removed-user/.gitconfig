restricts provider libraries via:
`ssh-agent -P`
defaulting to:
`/usr/lib*/*,/usr/local/lib*/*`

Usually the libraries required for Authenticator usage over USB-HID are baked in 


# How to Check if OpenSSH Has Built-In FIDO2 / USB HID Support

OpenSSH supports FIDO2 security keys either via **built-in USB HID support** (`--with-security-key-builtin`, referenced internally as `internal`) or via an **external provider shared library** (`SSH_SK_PROVIDER=/path/to/libsk-libfido2.so`).

---

## Test 1: Check Linked Libraries (`ldd`)

Inspect `ssh` or `ssh-sk-helper` to see if `libfido2` is linked directly into the binary:

```sh
ldd "\$(command -v ssh)" | grep -i fido
ldd /usr/lib/ssh/ssh-sk-helper /usr/libexec/openssh/ssh-sk-helper 2>/dev/null | grep -i fido
```

* **`libfido2.so` is listed:** Built-in HID support is compiled in (`SSH_SK_PROVIDER=internal` works out of the box).
* **No output:** Built-in HID is **not** compiled in; you must point `SSH_SK_PROVIDER` to an external `sk-libfido2.so` library.

---

## Test 2: Force `SSH_SK_PROVIDER=internal`

OpenSSH reserves the keyword `internal` for its built-in USB HID driver. Run `ssh-add` with verbose logging to test it directly:

```sh
SSH_SK_PROVIDER=internal ssh-add -vvv -K
```

* **Built-in HID enabled:** Proceeds to scan for USB HID FIDO2 devices (or prompts for PIN / touch).
* **Built-in HID disabled:** Immediately fails with `no support for built-in security keys` or `dlopen internal: cannot open shared object file`.

---

## Test 3: Inspect Binary Strings (`strings`)

If you do not have a hardware token connected, check `ssh-sk-helper` for internal `sk-usbhid.c` symbols and messages:

```sh
strings /usr/lib/ssh/ssh-sk-helper /usr/libexec/openssh/ssh-sk-helper 2>/dev/null | grep -E 'sk_usbhid|no fido2 devices found|sk_api_version'
```

* **Matches `sk_usbhid` / `no fido2 devices found`:** Built-in HID support is compiled in.
* **No matches:** Built-in HID is absent.

---

## Common OS / Distro Defaults

| OS / Distribution | Built-in HID (`--with-security-key-builtin`) | Notes |
| :--- | :--- | :--- |
| **Debian / Ubuntu** | **Yes** | Linked directly to `libfido2` |
| **Arch Linux** | **Yes** | Linked directly to `libfido2` |
| **Alpine Linux** | **No** (base `openssh`) | Requires `openssh-sk-helper` + external `libsk-libfido2.so` |
| :--- | :--- | :--- |

| **macOS (Apple built-in)** | **No** | irrelevant, wtf would you use that trash? |
| **RHEL** | **??** | irrelevant, wtf would you use that trash? |
| **NixOS** | **Yes** (default `openssh`) | irrelevant, wtf would you use that trash? |
