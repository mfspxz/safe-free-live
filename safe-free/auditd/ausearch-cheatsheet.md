# ausearch Cheatsheet for Safe-Free

This document provides the standard `ausearch` commands used to audit events related to the Safe-Free filesystem protection and deletion workflow.

## Required Audit Keys
The following commands rely on keys defined in `safe-free/auditd/50-safe-free.rules`.

### 1. Monitor Protected Build Directories
Search for all recent access or modification attempts on directories flagged as `protected_build`.
```bash
ausearch -k protected_build -ts recent
```

### 2. Trace Deletion Events for a Specific Path
Search for deletion or unlink events associated with a specific file or directory path.
```bash
ausearch -k delete -f <path>
```

### 3. Audit Spare List Access
Search for any events related to the modification or reading of the signed spare lists.
```bash
ausearch -k spare_list
```

## Testing the Rules
To verify these rules are working, perform the following dummy actions (as root/sudo) and run the corresponding command:

1. **Test Protected Build**: Attempt to `touch` a file in a directory monitored by the `protected_build` key.
   - Run: `ausearch -k protected_build -ts recent`
2. **Test Delete**: Attempt to `rm` a file monitored by the `delete` key.
   - Run: `ausearch -k delete -f /path/to/file`
3. **Test Spare List**: Attempt to `cat` or `vi` the `SPARE_LIST.json` file.
   - Run: `ausearch -k spare_list`

## Test output (driver-appended)
