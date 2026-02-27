import SwiftUI
import Testing

@testable import Navigation

@Test("Navigator Initialization")
@MainActor
func testNavigatorInitialization() {
    let navigator = Navigator()
    #expect(navigator.path.isEmpty, "Navigator should initialize with an empty path.")
    #expect(navigator.alert == nil, "Navigator should initialize without an alert.")
    #expect(navigator.sheet == nil, "Navigator should initialize without a sheet.")
    #expect(navigator.confirmDialog == nil, "Navigator should initialize without a confirmation dialog.")
}

@Test("Navigator Initialization Hashable Path")
@MainActor
func testNavigatorInitializationHashablePath() {
    enum Path: Hashable {
        case testPath
    }
    let navigator = Navigator(path: [Path.testPath])
    #expect(navigator.path.isEmpty == false, "Navigator should initialize with a path.")
    #expect(navigator.alert == nil, "Navigator should initialize without an alert.")
    #expect(navigator.sheet == nil, "Navigator should initialize without a sheet.")
    #expect(navigator.confirmDialog == nil, "Navigator should initialize without a confirmation dialog.")
}

@Test("Navigator Initialization Codable Path")
@MainActor
func testNavigatorInitializationCodablePath() {
    let navigator = Navigator(path: ["TestPath"])
    #expect(navigator.path.isEmpty == false, "Navigator should initialize with a path.")
    #expect(navigator.alert == nil, "Navigator should initialize without an alert.")
    #expect(navigator.sheet == nil, "Navigator should initialize without a sheet.")
    #expect(navigator.confirmDialog == nil, "Navigator should initialize without a confirmation dialog.")
}

@Test("Append to Path")
@MainActor
func testAppendToPath() {
    let navigator = Navigator()
    navigator.append("TestPath")
    #expect(navigator.path.count == 1, "Navigator path should contain one element.")
}

@Test("Remove Last from Path")
@MainActor
func testRemoveLastFromPath() {
    let navigator = Navigator()
    navigator.append("TestPath")
    navigator.dismiss()
    #expect(navigator.path.isEmpty, "Navigator path should be empty after removing the last element.")
}

@Test("Pop to Root")
@MainActor
func testPopToRoot() {
    let navigator = Navigator()
    navigator.append("Path1")
    navigator.append("Path2")
    navigator.popToRoot()
    #expect(navigator.path.isEmpty, "Navigator path should be empty after popping to root.")
    #expect(navigator.alert == nil, "Navigator should reset alert after popping to root.")
    #expect(navigator.sheet == nil, "Navigator should reset sheet after popping to root.")
    #expect(navigator.confirmDialog == nil, "Navigator should reset confirmation dialog after popping to root.")
}

@Test("Alert Presentation")
@MainActor
func testAlertPresentation() {
    let navigator = Navigator()
    navigator.alert(title: "Test Alert", message: { Text("") }, actions: {
        NavigatorButton("OK", action: { $0.dismiss() })
    })
    #expect(navigator.alert != nil, "Navigator should present an alert.")
    #expect(navigator.alert?.title == "Test Alert", "Navigator alert should have the correct title.")
}

@Test("Dismiss Alert")
@MainActor
func testDismissAlert() {
    let navigator = Navigator()
    navigator.alert(title: "Dismiss Alert", message: EmptyView.init, actions: EmptyView.init)
    navigator.dismiss()
    #expect(navigator.alert == nil, "Navigator alert should be nil after dismissal.")
}

@Test("Sheet Presentation")
@MainActor
func testSheetPresentation() {
    let navigator = Navigator()
    navigator.sheet {
        Text("Sheet Content")
    }
    #expect(navigator.sheet != nil, "Navigator should present a sheet.")
}

@Test("Dismiss Sheet")
@MainActor
func testDismissSheet() {
    let navigator = Navigator()
    navigator.sheet {
        Text("Sheet Content")
    }
    navigator.dismiss()
    #expect(navigator.sheet == nil, "Navigator sheet should be nil after dismissal.")
}

@Test("Confirmation Dialog Presentation")
@MainActor
func testConfirmationDialogPresentation() {
    let navigator = Navigator()
    navigator.confirmDialog(
        title: "Confirm Dialog",
        message: { Text("Are you sure?") },
        actions: {
            NavigatorButton("Yes", action: { $0.dismiss() })
        }
    )
    #expect(navigator.confirmDialog != nil, "Navigator should present a confirmation dialog.")
    #expect(navigator.confirmDialog?.title == "Confirm Dialog", "Navigator confirmation dialog should have the correct title.")
}

@Test("Dismiss Confirmation Dialog")
@MainActor
func testDismissConfirmationDialog() {
    let navigator = Navigator()
    navigator.confirmDialog(
        title: "Dismiss Dialog",
        message: { Text("Message") },
        actions: {
            NavigatorButton("Dismiss", action: { $0.dismiss() })
        }
    )
    navigator.dismiss()
    #expect(navigator.confirmDialog == nil, "Navigator confirmation dialog should be nil after dismissal.")
}

// MARK: - Path Management Tests

@Test("Remove Last with Explicit Count")
@MainActor
func testRemoveLastWithCount() {
    let navigator = Navigator()
    navigator.append("Path1")
    navigator.append("Path2")
    navigator.append("Path3")
    #expect(navigator.path.count == 3)
    navigator.removeLast(2)
    #expect(navigator.path.count == 1, "removeLast(2) should remove exactly two elements.")
}

@Test("Multiple Appends")
@MainActor
func testMultipleAppends() {
    let navigator = Navigator()
    navigator.append("A")
    navigator.append("B")
    navigator.append("C")
    #expect(navigator.path.count == 3, "Navigator path should contain three elements after three appends.")
}

@Test("Remove Last Default Count")
@MainActor
func testRemoveLastDefaultCount() {
    let navigator = Navigator()
    navigator.append("A")
    navigator.append("B")
    navigator.removeLast()
    #expect(navigator.path.count == 1, "removeLast() should remove exactly one element by default.")
}

// MARK: - Dismiss Priority Tests

@Test("Dismiss Prioritizes Alert over Confirm Dialog")
@MainActor
func testDismissPrioritizesAlertOverConfirmDialog() {
    let navigator = Navigator()
    navigator.confirmDialog(
        title: "Dialog",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    navigator.alert(
        title: "Alert",
        message: { Text("Alert Message") },
        actions: { EmptyView() }
    )
    #expect(navigator.alert != nil)
    #expect(navigator.confirmDialog != nil)
    navigator.dismiss()
    #expect(navigator.alert == nil, "Dismiss should clear alert first.")
    #expect(navigator.confirmDialog != nil, "Confirm dialog should remain after dismissing alert.")
}

@Test("Dismiss Prioritizes Confirm Dialog over Sheet")
@MainActor
func testDismissPrioritizesConfirmDialogOverSheet() {
    let navigator = Navigator()
    navigator.sheet { Text("Sheet") }
    navigator.confirmDialog(
        title: "Dialog",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    #expect(navigator.sheet != nil)
    #expect(navigator.confirmDialog != nil)
    navigator.dismiss()
    #expect(navigator.confirmDialog == nil, "Dismiss should clear confirm dialog first.")
    #expect(navigator.sheet != nil, "Sheet should remain after dismissing confirm dialog.")
}

@Test("Dismiss Prioritizes Sheet over Path")
@MainActor
func testDismissPrioritizesSheetOverPath() {
    let navigator = Navigator()
    navigator.append("Path1")
    navigator.sheet { Text("Sheet") }
    #expect(navigator.sheet != nil)
    #expect(navigator.path.count == 1)
    navigator.dismiss()
    #expect(navigator.sheet == nil, "Dismiss should clear sheet first.")
    #expect(navigator.path.count == 1, "Path should remain after dismissing sheet.")
}

@Test("Dismiss Falls Through to Path")
@MainActor
func testDismissFallsThroughToPath() {
    let navigator = Navigator()
    navigator.append("Path1")
    navigator.append("Path2")
    #expect(navigator.path.count == 2)
    navigator.dismiss()
    #expect(navigator.path.count == 1, "Dismiss should remove last path element when no dialogs are present.")
}

// MARK: - Pop to Root with Active Dialogs

@Test("Pop to Root Clears All Active Dialogs")
@MainActor
func testPopToRootClearsAllDialogs() {
    let navigator = Navigator()
    navigator.append("Path1")
    navigator.append("Path2")
    navigator.alert(
        title: "Alert",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    navigator.sheet { Text("Sheet") }
    navigator.confirmDialog(
        title: "Dialog",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    navigator.popToRoot()
    #expect(navigator.path.isEmpty, "Path should be empty after popToRoot.")
    #expect(navigator.alert == nil, "Alert should be nil after popToRoot.")
    #expect(navigator.sheet == nil, "Sheet should be nil after popToRoot.")
    #expect(navigator.confirmDialog == nil, "Confirm dialog should be nil after popToRoot.")
}

// MARK: - Model Identity Tests

@Test("NavigatorAlert Has Unique ID")
@MainActor
func testNavigatorAlertUniqueID() {
    let alert1 = Navigator.NavigatorAlert(
        title: "Alert 1",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    let alert2 = Navigator.NavigatorAlert(
        title: "Alert 2",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    #expect(alert1.id != alert2.id, "Each NavigatorAlert should have a unique ID.")
}

@Test("NavigatorSheet Has Unique ID")
@MainActor
func testNavigatorSheetUniqueID() {
    let sheet1 = Navigator.NavigatorSheet(content: { Text("Sheet 1") })
    let sheet2 = Navigator.NavigatorSheet(content: { Text("Sheet 2") })
    #expect(sheet1.id != sheet2.id, "Each NavigatorSheet should have a unique ID.")
}

@Test("NavigatorConfirmDialog Has Unique ID")
@MainActor
func testNavigatorConfirmDialogUniqueID() {
    let dialog1 = Navigator.NavigatorConfirmDialog(
        title: "Dialog 1",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    let dialog2 = Navigator.NavigatorConfirmDialog(
        title: "Dialog 2",
        message: { Text("Message") },
        actions: { EmptyView() }
    )
    #expect(dialog1.id != dialog2.id, "Each NavigatorConfirmDialog should have a unique ID.")
}

// MARK: - Sheet onDismiss Callback

@Test("NavigatorSheet Stores onDismiss Callback")
@MainActor
func testNavigatorSheetOnDismissCallback() {
    var dismissed = false
    let sheet = Navigator.NavigatorSheet(
        content: { Text("Sheet") },
        onDismiss: { dismissed = true }
    )
    #expect(sheet.onDismiss != nil, "Sheet should store an onDismiss callback.")
    sheet.onDismiss?()
    #expect(dismissed, "onDismiss callback should execute when invoked.")
}

@Test("NavigatorSheet Without onDismiss")
@MainActor
func testNavigatorSheetWithoutOnDismiss() {
    let sheet = Navigator.NavigatorSheet(content: { Text("Sheet") })
    #expect(sheet.onDismiss == nil, "Sheet should have nil onDismiss when none is provided.")
}

@Test("Sheet with onDismiss via Navigator")
@MainActor
func testSheetWithOnDismissViaNavigator() {
    var callbackInvoked = false
    let navigator = Navigator()
    navigator.sheet(content: { Text("Sheet") }, onDismiss: { callbackInvoked = true })
    #expect(navigator.sheet != nil, "Navigator should present a sheet.")
    navigator.sheet?.onDismiss?()
    #expect(callbackInvoked, "onDismiss callback should be invocable from the stored sheet.")
}

// MARK: - Alert Replacement

@Test("Presenting New Alert Replaces Existing")
@MainActor
func testAlertReplacement() {
    let navigator = Navigator()
    navigator.alert(title: "First", message: { EmptyView() }, actions: { EmptyView() })
    let firstID = navigator.alert?.id
    navigator.alert(title: "Second", message: { EmptyView() }, actions: { EmptyView() })
    #expect(navigator.alert?.title == "Second", "New alert should replace the existing one.")
    #expect(navigator.alert?.id != firstID, "New alert should have a different ID.")
}
