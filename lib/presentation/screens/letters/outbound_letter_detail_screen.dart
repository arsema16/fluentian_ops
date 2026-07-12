// lib/presentation/screens/letters/outbound_letter_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/letter_model.dart';
import '../../../data/repositories/letter_repository.dart';
import '../../../widgets/info_row.dart';
import '../../../widgets/status_badge.dart';

class OutboundLetterDetailScreen extends StatefulWidget {
  final String letterId;
  const OutboundLetterDetailScreen({super.key, required this.letterId});

  @override
  State<OutboundLetterDetailScreen> createState() => _OutboundLetterDetailScreenState();
}

class _OutboundLetterDetailScreenState extends State<OutboundLetterDetailScreen> {
  final _repo = LetterRepository();
  OutboundLetterModel? _letter;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final letter = await _repo.getOutboundById(widget.letterId);
    if (mounted) setState(() { _letter = letter; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_letter == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Outbound Letter Detail')),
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
        title: const Text('Outbound Letter Detail'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/letters/outbound/edit/${letter.id}');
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
                        child: Text(letter.subject,
                            style: const TextStyle(
                                fontSize: 20, fontWeight: FontWeight.bold)),
                      ),
                      StatusBadge.fromOutboundStatus(letter.status),
                    ],
                  ),
                  const Divider(height: 24),
                  InfoRow(label: 'Reference #', value: letter.referenceNumber),
                  InfoRow(label: 'Recipient', value: letter.recipient),
                  InfoRow(
                    label: 'Sent Date',
                    value: DateFormat('MMM d, yyyy').format(letter.sentDate),
                  ),
                  InfoRow(label: 'Prepared By', value: letter.preparedBy),
                  if (letter.description != null)
                    InfoRow(label: 'Description', value: letter.description!),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
