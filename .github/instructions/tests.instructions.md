---
applyTo: "**/{test,tests,__tests__,spec,specs}/**,**/*.{test,spec}.*,**/test_*"
---
# Tests

- Load the `test-design` skill before writing or changing tests.
- During a bug fix (`.sdlc/fix-mode` exists) test files are locked. Make the failing test pass by changing the
  code. If you believe the test is wrong, stop and say so; do not edit it.
- Never skip, delete or loosen an assertion to make a build green.
- Fixtures use synthetic or masked data, never customer production data or real credentials.
