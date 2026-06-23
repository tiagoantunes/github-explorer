# Claude Code Configuration

This document describes the Claude Code (AI coding assistant) configuration used for developing the Github Explorer iOS app.

## Claude Code Version

- **Tool**: Claude Code CLI
- **Model**: Claude Opus 4.6
- **Platform**: macOS (Darwin 25.3.0)
- **Shell**: zsh

## Development Environment

```yaml
Working directory: ~/Workspace/github-explorer
Git repository: Yes (initialized)
Platform: darwin
Shell: zsh
OS Version: Darwin 25.3.0
Xcode Version: 15.0+
iOS Target: 17.0+
```

## Skills Used

The following Claude Code skills were available and utilized during development:

### 1. build-and-test
**Purpose**: Build iOS frameworks/apps and run unit tests
**Usage**: Used to run the 38 unit tests after mapper tests were added
**Command Pattern**:
```bash
cd /path/to/project
xcodebuild test -scheme GithubExplorer \
  -destination 'platform=iOS Simulator,id={UUID}' \
  -derivedDataPath dd
```

### 2. commit-msg (Indirectly)
**Purpose**: Generate valid commit messages following Conventional Commits
**Usage**: All commits follow consistent format with:
- Clear, descriptive titles
- Detailed body explaining changes
- Bullet points for implementation details
- Benefits section explaining architectural value
- Co-Authored-By: Claude Opus 4.6 footer

### Skills NOT Used
- swiftlint-ci (no SwiftLint in project)
- mitigate-ci-errors (no CI setup)
- migrate-spark-components (no Spark design system)
- observable-migration (already using @Observable from start)
- gerrit (using Git, not Gerrit)

## Tool Usage Strategy

### Preferred Tools by Task

1. **Reading Files**: `Read` tool with line numbers
2. **Editing Files**: `Edit` tool for precise changes (preserves indentation)
3. **Creating Files**: `Write` tool for new files
4. **File Search**: `Glob` tool for pattern matching
5. **Code Search**: `Grep` tool for content search
6. **Git Operations**: `Bash` tool with git commands
7. **Build/Test**: `Bash` tool with xcodebuild
8. **Exploration**: `Task` tool with Explore agent (when needed)

### Tool Call Optimization

- **Parallel Reads**: When reading multiple independent files, call Read multiple times in single message
- **Sequential Edits**: When edits depend on each other, execute sequentially
- **Batch Operations**: Group related file operations when possible

## Development Workflow

### Phase 1: Planning
1. User provides requirements
2. AI enters plan mode (if needed)
3. Design architecture and implementation approach
4. Get user approval on approach

### Phase 2: Implementation
1. Create/modify files incrementally
2. Build frequently to catch errors early
3. Run tests after each feature
4. Commit with descriptive messages

### Phase 3: Review & Refactor
1. User provides feedback or screenshots
2. AI analyzes and suggests improvements
3. Implement refinements
4. Amend commits when fixing same area
5. Run full test suite

### Phase 4: Documentation
1. Update README with comprehensive docs
2. Update AI.md with all prompts
3. Create/update configuration files
4. Final commit with documentation

## Git Commit Strategy

### Commit Message Format

```
{Title - imperative, 50 chars max}

{Detailed description of what changed and why}

**{Section}:**
- Bullet points describing changes
- Each point is specific and actionable

**{Benefits}:**
- Why these changes improve the codebase
- Architectural or technical advantages

Co-Authored-By: Claude Opus 4.6 <noreply@anthropic.com>
```

### Commit Principles

1. **Atomic Commits**: Each commit is a logical, buildable unit
2. **Descriptive**: Clear explanation of what and why
3. **Incremental**: Small, focused changes
4. **Professional**: Production-quality commit messages
5. **Amend When Appropriate**: Fix issues in same area by amending
6. **Never Force Push**: Respect shared history

## Code Quality Guidelines

### Architecture Principles

1. **MVVM-C Pattern**: Clear separation of concerns
2. **Protocol-Oriented**: Dependencies injected via protocols
3. **DTO Pattern**: Separate API structure from domain models
4. **Actor-Based Networking**: Thread-safe by design
5. **@Observable**: Modern Swift observation (iOS 17+)

### Code Style

1. **File Headers**: Consistent format with copyright
2. **MARK Comments**: Logical section organization
3. **Access Control**: Explicit private/internal/public
4. **Naming**: Clear, self-documenting names
5. **Extensions**: Group related functionality
6. **Comments**: Only when logic isn't self-evident

### Testing Strategy

1. **Protocol-Based Mocks**: Test doubles for all dependencies
2. **Arrange-Act-Assert**: Clear test structure
3. **Descriptive Test Names**: test{Method}_{Scenario}_{ExpectedResult}
4. **Edge Cases**: Test nullable fields, empty arrays, large values
5. **Fast Execution**: All tests run in < 0.1 seconds

## AI Interaction Patterns

### Effective Prompts

✅ **Good Prompts:**
- "lets review the project, clean architecture, points of improvement"
- "add mapper tests and amend it in corresponding commit"
- "run the tests"
- "choose the best architecture one"

❌ **Avoid:**
- Vague requests without context
- Asking AI to make decisions without user input on preferences
- Skipping review steps

### User Feedback Integration

1. **Screenshots**: User provides visual feedback
2. **Specific Issues**: User points out exact problems
3. **Preferences**: User clarifies desired behavior
4. **Architecture Decisions**: User has final say on approach

### AI Reasoning Process

1. **Analysis**: Understand current state and requirements
2. **Options**: Consider multiple approaches
3. **Recommendation**: Explain pros/cons
4. **Implementation**: Execute chosen approach
5. **Verification**: Run tests and build
6. **Documentation**: Update docs with decisions

## Error Handling

### Build Errors
1. Read error message carefully
2. Identify root cause (missing file, syntax, type error)
3. Fix with minimal changes
4. Rebuild to verify
5. Amend commit if fixing recent change

### Test Failures
1. Read test failure output
2. Understand expected vs actual behavior
3. Fix implementation or test (whichever is wrong)
4. Rerun tests to verify
5. Add additional tests if gap found

### User Feedback
1. Acknowledge issue
2. Ask clarifying questions if needed
3. Propose solution
4. Implement after approval
5. Verify with user

## Lessons Learned

### What Worked Well

1. **Plan Mode**: Upfront planning saved time
2. **Incremental Commits**: Easy to review and revert
3. **Test-First**: Caught issues early
4. **User Feedback**: Iterative refinement improved quality
5. **Architecture Review**: Identified improvement areas

### Challenges Overcome

1. **Pull-to-Refresh**: Native iOS patterns vs custom implementations
2. **DTO Layer**: Separating API from domain models
3. **ViewController Size**: Refactoring into manageable pieces
4. **Test Coverage**: Adding mapper tests after implementation
5. **Localization**: Type-safe approach with L10n enum

### Best Practices Established

1. Always run tests after changes
2. Commit when feature is complete and tested
3. Amend commits when fixing same area
4. Use protocols for testability
5. Document architectural decisions
6. Maintain clean git history

---

## Configuration Files Used

- **AI.md**: Complete prompt history and development log
- **CLAUDE.md**: This file - Claude Code configuration
- **README.md**: Project documentation and architecture guide
- **.gitignore**: Standard iOS exclusions
- **project.yml**: XcodeGen project configuration (if used)

## External Tools

- **Xcode**: 15.0+ for iOS development
- **xcodebuild**: Command-line build tool
- **Git**: Version control
- **Simulator**: iOS Simulator for testing

---

**This configuration enabled efficient, high-quality iOS development with AI assistance.**
