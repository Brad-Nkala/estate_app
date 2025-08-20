import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseConfig {
  static Future<void> init() async {
    await Supabase.initialize(
      url: 'https://pxnjdwmbivjoohqgdmzm.supabase.co',
      anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InB4bmpkd21iaXZqb29ocWdkbXptIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NTQzMjk5MzQsImV4cCI6MjA2OTkwNTkzNH0.HhIjtfIt_VzXPyJ0RzrcGjxm_LxFHD43Il0o-dIbeWE',
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
