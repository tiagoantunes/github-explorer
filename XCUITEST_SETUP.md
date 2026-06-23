# XCUITest Setup Instructions

## What Was Created

A proper **XCUITest** target with real end-to-end UI tests that:
- Launch the actual app
- Simulate real user interactions (tap, scroll, search)
- Verify UI elements and navigation
- Test complete user flows

**File created:** `GithubExplorerUITests/GithubExplorerUITests.swift` (25 tests)

## Setup Instructions

Since XCUITest requires a separate test target, you need to add it in Xcode:

### Step 1: Create UI Test Target in Xcode

1. Open `GithubExplorer.xcodeproj` in Xcode
2. Go to **File → New → Target...**
3. Select **iOS → Test → UI Testing Bundle**
4. Click **Next**
5. Configure the target:
   - **Product Name**: `GithubExplorerUITests`
   - **Team**: Your team
   - **Organization Identifier**: Same as main app
   - **Project**: GithubExplorer
   - **Target to be Tested**: GithubExplorer (select the app target)
6. Click **Finish**

Xcode will create a default `GithubExplorerUITests` target and folder.

### Step 2: Replace Default Test File

1. In Xcode Project Navigator, expand `GithubExplorerUITests` group
2. Delete the default `GithubExplorerUITests.swift` file (Move to Trash)
3. Right-click `GithubExplorerUITests` group
4. Select **Add Files to "GithubExplorer"...**
5. Navigate to the `GithubExplorerUITests` folder you see in Finder
6. Select `GithubExplorerUITests.swift` (the one I created)
7. Ensure target **GithubExplorerUITests** is checked
8. Click **Add**

### Step 3: Update Scheme (if needed)

1. Go to **Product → Scheme → Edit Scheme...**
2. Select **Test** in the left sidebar
3. Ensure **GithubExplorerUITests** is checked
4. Click **Close**

### Step 4: Run UI Tests

You can now run the UI tests:

**In Xcode:**
```
Product → Test (Cmd+U)
```

Or run only UI tests:
```
Product → Perform Action → Test "GithubExplorerUITests" (Cmd+Ctrl+U)
```

**Via Command Line:**
```bash
cd /path/to/github-explorer

xcodebuild test \
  -scheme GithubExplorer \
  -project GithubExplorer.xcodeproj \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:GithubExplorerUITests \
  -derivedDataPath dd
```

## What's Tested (25 UI Tests)

### 1. Initial Load (4 tests)
- ✅ App launches successfully
- ✅ Shows repositories list
- ✅ Shows sort button
- ✅ Shows search bar

### 2. Sort Functionality (5 tests)
- ✅ Tapping sort button shows options
- ✅ Changing sort to "Forks"
- ✅ Changing sort to "Last Updated"
- ✅ Dismissing action sheet
- ✅ Sort button label updates

### 3. Search Functionality (3 tests)
- ✅ Tapping search bar activates it
- ✅ Typing language and searching
- ✅ Clearing search

### 4. Repository List (3 tests)
- ✅ Displays repository cells
- ✅ Tapping cell navigates to detail
- ✅ Scrolling loads more (pagination)

### 5. Pull to Refresh (1 test)
- ✅ Pull down gesture triggers refresh

### 6. Repository Detail (2 tests)
- ✅ Shows repository information
- ✅ Back button returns to list

### 7. Error Handling (1 test)
- ✅ Handles network conditions gracefully

### 8. Performance (2 tests)
- ✅ App launch performance
- ✅ Scrolling performance

### 9. Integration Tests (4 tests)
- ✅ Search + Sort combination
- ✅ Search + Navigate to detail
- ✅ Sort + Navigate to detail
- ✅ Pagination + Detail navigation

## Expected Results

All 25 UI tests should pass ✅

**Note:** UI tests are **much slower** than unit tests (takes 2-5 minutes) because they:
- Launch the actual app for each test
- Perform real UI interactions
- Wait for animations
- Make real network requests

## Test Coverage Impact

With XCUITests added:
- **Unit Tests**: 28 tests (fast, < 1 second)
- **UI Tests**: 25 tests (slow, 2-5 minutes)
- **Total**: 53 tests

Coverage: Unit tests already cover business logic (45%). UI tests verify end-to-end flows but don't increase code coverage metrics (they test the integrated app, not specific lines).

## Troubleshooting

### "Unable to find target"
- Ensure you created the UI test target in Xcode (Step 1)
- Check that `GithubExplorerUITests` appears in target list

### Tests timeout
- Increase timeout values in tests
- Check that app builds and runs on simulator
- Ensure simulator is not too slow

### "App doesn't launch"
- Verify the app target builds successfully
- Check that UI test target has proper dependencies
- Ensure scheme includes the UI test target

### Network issues
- UI tests make real network requests to GitHub API
- Rate limiting may cause failures (60 requests/hour)
- Tests assume network connectivity

## CI/CD Integration

To run UI tests in CI:

```bash
# Start simulator first
xcrun simctl boot "iPhone 15" || true

# Run tests
xcodebuild test \
  -scheme GithubExplorer \
  -project GithubExplorer.xcodeproj \
  -destination 'platform=iOS Simulator,name=iPhone 15' \
  -only-testing:GithubExplorerUITests \
  -derivedDataPath dd \
  | xcpretty
```

**Note:** UI tests in CI need:
- Simulator running
- Network connectivity
- More time (5-10 minutes)
- Higher timeout values

## Best Practices

1. **Run UI tests less frequently** - They're slow, run before releases
2. **Keep UI tests focused** - Test critical user flows only
3. **Use accessibility identifiers** - Add `.accessibilityIdentifier()` to views for reliable selection
4. **Handle network conditions** - UI tests make real API calls
5. **Test on different devices** - iPhone SE, iPhone Pro Max, iPad

## Why This Approach?

✅ **Real end-to-end tests** - Actual app launches and runs
✅ **User-focused** - Tests what users actually do
✅ **Native XCUITest** - No external dependencies
✅ **Catches integration issues** - Tests complete flows
✅ **Xcode integrated** - Built-in tools and reporting

## Next Steps

After setup:
1. Run all tests (Unit + UI) with Cmd+U
2. Review test results in Xcode Test Navigator
3. Check test coverage report
4. Add more UI tests for edge cases if needed

---

**Total Test Suite:**
- 28 Unit Tests (fast, business logic)
- 25 UI Tests (slow, end-to-end flows)
- **53 tests total** ✅
