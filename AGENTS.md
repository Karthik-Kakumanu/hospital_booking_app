# MediKonn development rules

- Preserve working functionality and avoid unnecessary rewrites.
- Never leave malformed Dart syntax in the workspace.
- Format every modified Dart file before validation.
- Run `flutter analyze` after each meaningful implementation batch.
- Run relevant tests before proceeding to the next phase.
- Do not create backup Dart source directories inside the active Flutter workspace.
- Do not suppress legitimate analyzer errors.
- Do not introduce unnecessary dependency upgrades.
- Never report successful implementation without actual verification.
- Never push to GitHub while compilation errors exist.
