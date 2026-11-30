# UI Compatibility Fixes

## Floating action button shadow

The app uses `material_ui`'s `FloatingActionButton`, whose constructor does not expose a `shadowColor` parameter. The purple cast shadow is therefore rendered by a circular `Container` decoration using `BoxShadow`, while the FAB itself uses zero elevation. This preserves the visual effect without passing an unsupported argument.
