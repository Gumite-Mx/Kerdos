# Kerdos — AI Agent Instructions

## Verification Commands
Before committing or completing any task, run:

```bash
flutter analyze
```
Expected: **No issues found**

```bash
flutter test
```
Expected: All tests passing

```bash
dart format --set-exit-if-changed lib/
```
Expected: No formatting changes needed

## Database Commands
```bash
supabase db query --db-url "postgresql://postgres:{password}@db.{ref}.supabase.co:5432/postgres" "SELECT ..."
supabase db push --db-url "postgresql://..."   # Push migrations
supabase db query --db-url "..." --file path/to/file.sql  # Run SQL file
```

## Project Conventions
- **State Management**: Riverpod (StateNotifier + Providers)
- **Navigation**: GoRouter
- **Architecture**: Clean Architecture (data/domain/presentation per feature)
- **Theme**: Outfit (titles) + Inter (body) via Google Fonts
- **Animations**: Rive for character, Lottie/FlutterAnimate for micro-interactions
- **Backend**: Supabase (Auth, PostgreSQL, Storage)
- **Naming**: `snake_case` for files, `camelCase` for variables/functions, `PascalCase` for classes
- **No comments in code** unless absolutely necessary for complex logic
