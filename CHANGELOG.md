# Changelog

## 0.1.1

- **Bug Fixes**:
  - Fixed Mustache syntax in templates that caused corrupted files.
  - Corrected `MasonService` to pass boolean flags for template logic.
  - Fixed directory validation to prevent creation of unwanted paths during tests/errors.
  - Cleaned up leftover test directories.

## 0.1.0

- **New Features**:
  - Added support for **Bloc** and **Cubit** state management.
  - Added support for **Flutter 3.47+ standalone UI packages** (`material_ui`, `cupertino_ui`) and compatibility bridge.
  - New `config` options: set default project directory and state management.
  - New flags for `create` command: `--wd` (working directory), `--state-management` (`-s`), and `--ui`.
  - Added a stylized welcome message for first-time users.
  - Redesigned command summary with a more professional look.
- **Improvements**:
  - Improved directory resolution logic with better error handling.
  - Updated project template to be more robust and consistent.
- **Bug Fixes**:
  - Fixed `build_runner` execution issues by optimizing the command and cleaning up the template.

## 0.0.1

- Initial version.
