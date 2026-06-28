import 'package:flutter/material.dart';

import '../data/seed.dart';
import '../services/auth_service.dart';
import '../utils/format_visuals.dart';
import '../widgets/age_format_card.dart';
import 'book_list_screen.dart';

/// Landing screen after sign-in ("Choose your child's age").
///
/// Shows a 3x2 grid of age-group x format cards (Word on the left column, PDF on
/// the right) that each open a [BookListScreen], plus a logout action. Seeds the
/// 12 built-in catalog entries on the first authenticated launch (idempotent).
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _auth = AuthService();
  static const _ageGroups = ['0-4', '4-8', '8-12'];

  @override
  void initState() {
    super.initState();
    // First authenticated launch seeds the catalog (idempotent, runs once).
    seedBooksIfEmpty().catchError((Object _) {});
  }

  void _openList(String ageGroup, String format) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookListScreen(ageGroup: ageGroup, format: format),
      ),
    );
  }

  Future<void> _logout() => _auth.signOut();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Children's Books"),
        actions: [
          IconButton(
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: _logout,
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                "Choose your child's age:",
                style: Theme.of(context)
                    .textTheme
                    .headlineSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 16),
              const Row(
                children: [
                  Expanded(child: _FormatHeader(format: 'docx')),
                  SizedBox(width: 12),
                  Expanded(child: _FormatHeader(format: 'pdf')),
                ],
              ),
              const SizedBox(height: 8),
              for (final age in _ageGroups) ...[
                Row(
                  children: [
                    Expanded(
                      child: AgeFormatCard(
                        ageGroup: age,
                        format: 'docx',
                        onTap: () => _openList(age, 'docx'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: AgeFormatCard(
                        ageGroup: age,
                        format: 'pdf',
                        onTap: () => _openList(age, 'pdf'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FormatHeader extends StatelessWidget {
  final String format;
  const _FormatHeader({required this.format});

  @override
  Widget build(BuildContext context) {
    final color = formatColor(format);
    return Column(
      children: [
        Icon(formatIcon(format), color: color, size: 28),
        const SizedBox(height: 4),
        Text(
          formatLabel(format),
          style: TextStyle(color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}
