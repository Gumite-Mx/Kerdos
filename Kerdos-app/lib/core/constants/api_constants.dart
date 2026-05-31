class ApiConstants {
  ApiConstants._();

  static const String supabaseUrl = String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://bdistkrcwwfxcxubsyfl.supabase.co',
  );

  static const String supabaseAnonKey = String.fromEnvironment(
    'SUPABASE_ANON_KEY',
    defaultValue:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImJkaXN0a3Jjd3dmeGN4dWJzeWZsIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Nzk4NDExNTQsImV4cCI6MjA5NTQxNzE1NH0.PSZvbNg5NPjsjsr141UlQ3AsZxV8e25D0lulXcLLJyk',
  );

  static bool get isConfigured =>
      supabaseAnonKey.isNotEmpty && supabaseUrl.isNotEmpty;
}
