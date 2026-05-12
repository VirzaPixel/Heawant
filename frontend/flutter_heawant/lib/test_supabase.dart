import 'package:supabase/supabase.dart';

void main() async {
  final client = SupabaseClient(
    'https://igpfjvcacwbwfdvgkbua.supabase.co',
    'sb_publishable_j7_A56JnQI46OiaZwO3wpg_PQ3lIexa',
  );
  
  try {
    print("Executing query...");
    final result = await client.from('animals').select();
    print("Query success! Result type: ${result.runtimeType}");
    print("Result: $result");
  } catch (e) {
    print("Query failed! Error type: ${e.runtimeType}");
    print("Error object: $e");
  }
}
