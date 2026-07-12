// lib/presentation/screens/reference_letters/reference_letter_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/reference_letter_model.dart';
import '../../../data/repositories/reference_letter_repository.dart';
import '../../../widgets/info_row.dart';
import '../../../widgets/status_badge.dart';

class ReferenceLetterDetailScreen extends StatefulWidget {
  final String letterId;
  const ReferenceLetterDetailScreen({super.key, required this.letterId});

  @override
  State<ReferenceLetterDetailScreen> createState() => _ReferenceLetterDetailScreenState();
}

class _ReferenceLetterDetailScreenState extends State<ReferenceLetterDetailScreen> {
  final _repo = ReferenceLetterRepository();
  ReferenceLetterModel? _letter;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final letter = await _repo.getById(widget.letterId);
    if (mounted) setState(() { _letter = letter; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_letter == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reference Letter Detail')),
        body: const Center(child: Text('Letter not found.')),
      );
    }

    final letter = _letter!;
    final canEdit = SessionService.isAdminOrManager();

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        title: const Text('Reference Letter Detail'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/reference-letters/edit/${letter.id}');
                _load();
              },
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(letter.personOrOrganization,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      StatusBadge.fromRefLetterStatus(letter.status),
                    ],
                  ),
                  const Divider(height: 24),
                  InfoRow(label: 'Reference #', value: letter.referenceNumber),
                  InfoRow(label: 'Purpose', value: letter.purpose),
                  InfoRow(
                    label: 'Issued Date',
                    value: DateFormat('MMM d, yyyy').format(letter.issuedDate),
                  ),
                  InfoRow(label: 'Prepared By', value: letter.preparedBy),
                  InfoRow(label: 'Approved By', value: letter.approvedBy),
                  if (letter.notes != null)
                    InfoRow(label: 'Notes', value: letter.notes!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
