# Claude Code Skills

This document describes the Claude Code skills configuration for the Github Explorer iOS app development.

## Skills Used

### build-and-test ✅ **USED**
**Purpose**: Build iOS frameworks/apps and run their unit tests using native iOS toolchain

**Usage in Project:**
- **When**: After implementing mapper tests (Phase 23)
- **Command**: "run the tests"
- **What it did**:
  - Selected best available iPhone simulator (iPhone 17, booted)
  - Generated Xcode project (if needed)
  - Ran `xcodebuild test` with appropriate flags
  - Used `-derivedDataPath dd` for local build artifacts
  - Piped output for clean test results

**Test Results:**
```
Test Suite 'All tests' passed
Executed 38 tests, with 0 failures (0 unexpected) in 0.055 seconds
```

**Test Coverage:**
- GithubAPIClientTests: 6 tests
- NetworkErrorTests: 6 tests
- OwnerMapperTests: 3 tests
- RepositoryMapperTests: 6 tests
- SearchResponseMapperTests: 4 tests
- RepositoryCacheTests: 10 tests
- RepositoriesViewModelTests: 8 tests
- RepositoryDetailViewModelTests: 6 tests
- RepositoriesViewControllerTests: 3 tests
- RepositoryTests: 3 tests
- RepositoryRepositoryTests: 4 tests

## Skills NOT Used

No other Claude Code skills were required for this project. All development was accomplished using:

1. **Standard Claude Code Tools**:
   - `Read` - Read source files
   - `Write` - Create new files
   - `Edit` - Modify existing files
   - `Glob` - Find files by pattern
   - `Grep` - Search code content
   - `Bash` - Git operations and xcodebuild commands

2. **Native iOS Tooling**:
   - Xcode for development
   - xcodebuild for building and testing
   - Git for version control
   - iOS Simulator for manual testing

## Why Minimal Skills?

The Github Explorer project demonstrates that **complex iOS development with AI assistance doesn't require specialized skills**. The standard tool set was sufficient because:

✅ **Clean Architecture**: MVVM-C pattern clearly separates concerns
✅ **Protocol-Oriented**: Testable design without custom tooling
✅ **Modern Swift**: Native async/await, @Observable, actors
✅ **Zero Dependencies**: No external packages to manage
✅ **Standard Git**: No special review process or CI/CD

## Development Workflow

### Without Custom Skills

**Feature Implementation:**
1. Plan architecture using AI reasoning
2. Create/modify files with Read/Write/Edit tools
3. Build with `xcodebuild` via Bash
4. Run tests with `xcodebuild test` via Bash
5. Commit with descriptive messages via Bash + git

**Testing:**
1. Unit tests: `xcodebuild test -scheme GithubExplorer`
2. Manual testing: Run in simulator with `Cmd+R`
3. Verify all tests pass before committing

**Git Workflow:**
1. Stage files: `git add`
2. Commit with message: `git commit -m "..."`
3. View history: `git log --oneline`
4. Amend when needed: `git commit --amend`

### With build-and-test Skill

**Simplified Testing:**
- User: "run the tests"
- AI: Automatically selects simulator, runs tests, reports results
- No need to manually construct xcodebuild commands

## Configuration Files

### No Custom Skill Configuration Required

Github Explorer is a **standalone project** that doesn't require:
- ❌ Custom skill definitions
- ❌ Project-specific scripts
- ❌ CI/CD integration
- ❌ Code review automation
- ❌ Lint configuration

### Only Standard Configuration

**Files present:**
- `.gitignore` - Standard iOS exclusions
- `project.yml` - XcodeGen configuration (optional)
- `GithubExplorer.xcodeproj` - Xcode project
- `AI.md` - AI prompts log
- `README.md` - Project documentation
- `CLAUDE.md` - Claude Code configuration
- `SETTINGS.md` - Settings and permissions
- `SKILLS.md` - This file

## Lessons Learned

### When Skills Are NOT Needed

Skills are optional when:
1. **Standard tooling works**: xcodebuild, git, Xcode
2. **Simple workflow**: No CI/CD or complex review process
3. **Clear architecture**: Code is self-explanatory
4. **Manual verification is acceptable**: Demo/portfolio project

### When Skills Add Value

Skills would add value if:
1. **CI/CD Integration**: Automated testing, deployment
2. **Code Review Process**: Gerrit, GitHub Actions
3. **Lint Enforcement**: SwiftLint, SwiftFormat
4. **Complex Build**: Multiple targets, schemes, configurations
5. **Migration Tasks**: Framework updates, deprecation fixes

## Conclusion

The Github Explorer project successfully demonstrates that **high-quality iOS development with AI assistance** can be achieved with:

- ✅ Claude Opus 4.6 model
- ✅ Standard Claude Code tools (Read, Write, Edit, Bash, etc.)
- ✅ One optional skill (build-and-test) for convenience
- ✅ Native iOS toolchain (Xcode, xcodebuild, Simulator)
- ✅ Clean architecture and testing practices

**No custom skills, scripts, or complex tooling required.**

---

**This minimal approach proves AI-assisted development can be simple, effective, and production-quality.**
