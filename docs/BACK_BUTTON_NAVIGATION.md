# Back Button and Previous-Screen Navigation

- The supplied `assets/images/arrow_button.png` is reused by `AppBackButton`.
- The source PNG points right, so the shared widget flips it horizontally and tints its filled silhouette black.
- The arrow is displayed directly on the screen with no purple circular background or persistent decoration. It retains a 44-by-44 transparent touch target for mobile usability.
- The Home screen never displays a back button, including when Home was reached from another tab.
- The Tasks, Notes, and Profile screens display the shared control in their top-left header area.
- `AppShell` keeps a lightweight tab history. Navigating between tabs pushes the previous tab; the back control pops the most recently visited tab.
- When a secondary screen is opened directly without history, Home is the fallback destination.
- Android/system back follows the same history when no in-page panel is open. Add-task and notification overlays continue to dismiss before leaving the current tab.
