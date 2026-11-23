# Test: Reproducible Build Verification (Task 127)

## Result: PASS — two identical hashes
Run live by the driver (run-test 127):

```
build 1 hash: 5ecb427174a9ccf8bfb9504771c66426e3a4fd27db2eb0604a59240158e1c2eb
build 2 hash: 5ecb427174a9ccf8bfb9504771c66426e3a4fd27db2eb0604a59240158e1c2eb
```

## Real procedure
The driver test builds a tiny deterministic script in
`driver/logs/test-tmp/repro-build.sh`:

```sh
#!/bin/sh
printf "deterministic-build-output\n" | sha256sum
```

and runs it twice, comparing the two sha256 outputs. They
match, so the dummy build is reproducible.

## Honesty note
This is a TOY reproducibility check, not a real build: the
"build" is a printf pipe with no compiler, no timestamps,
no paths. It proves the test harness can compare two build
hashes; it proves nothing about any real crate's
reproducibility. A real reproducibility test would rebuild
a cargo crate twice from clean target dirs and compare the
output tree hashes (the remediator's 117 output_hash
326e60c3… is the baseline such a test would compare
against). That test is not built yet.

## Executor errors corrected (gate)
The 127 executor's doc described a `make dummy` procedure
in shared-target with SOURCE_DATE_EPOCH and hash1.txt /
hash2.txt — none of that was run. The real test is the
script above. Doc rewritten at the 113–130 gate.
