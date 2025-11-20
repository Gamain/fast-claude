# Security Policy

## Supported Versions

| Version | Supported          |
| ------- | ------------------ |
| 1.0.x   | :white_check_mark: |

## Reporting a Vulnerability

We take the security of FastClaude seriously. If you believe you have found a security vulnerability, please report it to us as described below.

### How to Report

**Please do NOT report security vulnerabilities through public GitHub issues.**

Instead, please report them via email to **[INSERT SECURITY EMAIL]**.

You should receive a response within 48 hours. If for some reason you do not, please follow up via email to ensure we received your original message.

Please include the following information in your report:

- Type of issue (e.g., command injection, path traversal, etc.)
- Full paths of source file(s) related to the issue
- Location of the affected source code (file, line number)
- Step-by-step instructions to reproduce the issue
- Proof-of-concept or exploit code (if possible)
- Impact of the issue, including how an attacker might exploit it

### What to Expect

1. **Acknowledgment**: We will acknowledge receipt of your vulnerability report within 48 hours.

2. **Communication**: We will keep you informed about the progress of resolving the issue.

3. **Credit**: If you would like to be credited for your discovery, please let us know how you would like to be identified.

4. **Disclosure**: We ask that you give us reasonable time to address the issue before making any public disclosure.

## Security Best Practices for Users

### Configuration File Security

- **`projects.json`**: This file contains paths to your projects. Ensure it's not readable by unauthorized users.
- **File Permissions** (Linux/macOS):
  ```bash
  chmod 600 ~/.config/fastclaude/projects.json
  ```

### Shell Profile Security

FastClaude modifies your shell profile (`~/.bashrc`, `~/.zshrc`, or PowerShell Profile). Be aware that:

- Only trusted scripts should be sourced in your profile
- Review the FastClaude installation script before running
- The installation only adds a `source` command for the FastClaude script

### Path Validation

FastClaude validates project paths before execution:

- Paths are checked for existence
- Invalid paths are flagged with warnings
- No shell expansion of untrusted input

## Known Security Considerations

### Design Decisions

1. **Local Execution Only**: FastClaude runs entirely locally and does not make network requests.

2. **No Telemetry**: FastClaude does not collect or transmit any user data.

3. **Minimal Permissions**: FastClaude only needs read access to its configuration file and execute permissions for Claude Code.

4. **JSON Parsing**:
   - On systems with `jq`: Uses secure JSON parsing
   - On systems without `jq`: Uses grep/sed with careful input validation

### Potential Risks

1. **Path Injection**: If a malicious actor can modify your `projects.json`, they could potentially redirect project paths. Mitigate by securing file permissions.

2. **Profile Modification**: The installation script modifies shell profiles. Always review scripts before execution.

## Secure Development Practices

For contributors:

1. **Input Validation**: Always validate and sanitize user input
2. **Path Handling**: Use proper path escaping and validation
3. **No Eval**: Avoid using `eval` or similar constructs with user input
4. **Minimal Dependencies**: Keep external dependencies minimal to reduce attack surface

## Updates and Patches

Security updates will be released as new versions. To update:

**Windows:**
```powershell
# Re-run the installer
.\install.ps1
```

**Linux/macOS:**
```bash
# Re-run the installer
./install.sh
```

## Contact

For security-related inquiries that don't involve vulnerability reports, you can open a GitHub Discussion.

---

Thank you for helping keep FastClaude and our community safe!
