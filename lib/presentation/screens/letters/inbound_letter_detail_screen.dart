// lib/presentation/screens/letters/inbound_letter_detail_screen.dart
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/services/session_service.dart';
import '../../../data/models/letter_model.dart';
import '../../../data/repositories/letter_repository.dart';
import '../../../widgets/info_row.dart';
import '../../../widgets/status_badge.dart';

class InboundLetterDetailScreen extends StatefulWidget {
  final String letterId;
  const InboundLetterDetailScreen({super.key, required this.letterId});

  @override
  State<InboundLetterDetailScreen> createState() => _InboundLetterDetailScreenState();
}

class _InboundLetterDetailScreenState extends State<InboundLetterDetailScreen> {
  final _repo = LetterRepository();
  InboundLetterModel? _letter;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final letter = await _repo.getInboundById(widget.letterId);
    if (mounted) setState(() { _letter = letter; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_letter == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Inbound Letter Detail')),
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
        title: const Text('Inbound Letter Detail'),
        actions: [
          if (canEdit)
            IconButton(
              icon: const Icon(Icons.edit_outlined),
              onPressed: () async {
                await context.push('/letters/inbound/edit/${letter.id}');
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
                      StatusBadge.fromInboundStatus(letter.status),
                    ],
                  ),
                  const Divider(height: 24),
                  InfoRow(label: 'Reference #', value: letter.referenceNumber),
                  InfoRow(label: 'Sender', value: letter.sender),
                  InfoRow(
                    label: 'Received Date',
                    value: DateFormat('MMM d, yyyy').format(letter.receivedDate),
                  ),
                  InfoRow(label: 'Assigned Person', value: letter.assignedPerson),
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
