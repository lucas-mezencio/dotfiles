//@ pragma UseQApplication
import QtQuick
import Quickshell
import Quickshell.Io
import "bar"
import "panels"
import "notifications"
import "menu"
import "clipboard"
import "capture"

ShellRoot {
    Variants {
        model: Quickshell.screens

        Bar {
            required property ShellScreen modelData
            screen: modelData
            visible: Desktop.barVisible && !Desktop.presentation
        }
    }

    ControlPanel {}
    RapidModes {}

    DesktopMenu { id: desktopMenu }
    ClipboardOverlay { id: clipboardOverlay }
    CaptureOverlay { id: captureOverlay }

    Loader {
        active: BarLayout.dock
        sourceComponent: Variants {
            model: Quickshell.screens

            Dock {
                required property ShellScreen modelData
                screen: modelData
            }
        }
    }

    Loader {
        active: BarLayout.notifications
        sourceComponent: Toasts {
            visible: !Desktop.presentation && Notifications.groups.length > 0
        }
    }

    Loader {
        active: BarLayout.osd
        sourceComponent: Osd {}
    }

    IpcHandler {
        target: "desktop"

        function panel(name: string): void {
            Desktop.togglePanel(name, Desktop.focusedScreen);
        }

        function menu(route: string): void {
            clipboardOverlay.closeGallery();
            captureOverlay.cancel();
            desktopMenu.toggle(route);
        }

        function clipboard(): void {
            desktopMenu.hideMenu();
            captureOverlay.cancel();
            clipboardOverlay.toggle();
        }

        function capture(destination: string): void {
            desktopMenu.hideMenu();
            clipboardOverlay.closeGallery();
            Desktop.panel = "";
            captureOverlay.toggle(destination);
        }

        function brightness(percent: int, output: string): void {
            const screen = Quickshell.screens.find(screen => screen.name === output);
            Desktop.showOsd("Brilho", percent / 100, screen ?? null);
        }

        function toggleBar(): void {
            Desktop.barVisible = !Desktop.barVisible;
        }
    }
}
