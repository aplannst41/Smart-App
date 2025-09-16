import 'package:flutter/material.dart';
import '../utils/smart_method.dart';
import '../data/firestore_service.dart';
import 'package:firebase_core/firebase_core.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final FirestoreService _firestoreService = FirestoreService();
  List<Map<String, dynamic>> _decisions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDecisions();
  }

  Future<void> _loadDecisions() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final decisions = await _firestoreService.getAllDecisions();
      setState(() {
        _decisions = decisions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading decisions: $e')),
        );
      }
    }
  }

  Future<void> _deleteDecision(String decisionDocId) async {
    try {
      await _firestoreService.deleteDecision(decisionDocId);
      await _loadDecisions();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Decision deleted successfully')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error deleting decision: $e')),
        );
      }
    }
  }

  void _showDecisionDetails(Map<String, dynamic> decision) async {
    final completeData =
        await _firestoreService.getCompleteSmartDecision(decision['id']);
    if (completeData != null && mounted) {
      _showDecisionDetailsDialog(completeData);
    }
  }

  void _showDecisionDetailsDialog(Map<String, dynamic> completeData) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(completeData['decision']['title']),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Description: ${completeData['decision']['description']}',
                style: const TextStyle(fontSize: 16),
              ),
              const SizedBox(height: 16),
              const Text(
                'Criteria:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ...completeData['criteria']
                  .map<Widget>((criteria) => Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text(
                            '• ${criteria['name']} (Weight: ${criteria['weight']})'),
                      ))
                  .toList(),
              const SizedBox(height: 16),
              const Text(
                'Alternatives:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ...completeData['alternatives']
                  .map<Widget>((alternative) => Padding(
                        padding: const EdgeInsets.only(left: 8.0),
                        child: Text('• ${alternative['name']}'),
                      ))
                  .toList(),
              const SizedBox(height: 16),
              const Text(
                'Results:',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              ...completeData['results'].map<Widget>((result) {
                final alternative = completeData['alternatives'].firstWhere(
                  (alt) => alt['id'] == result['alternative_id'],
                  orElse: () => {'name': 'Unknown'},
                );
                return Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: Text(
                    '${result['rank']}. ${alternative['name']} (Score: ${result['total_score'].toStringAsFixed(2)})',
                    style: TextStyle(
                      fontWeight: result['rank'] == 1
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: result['rank'] == 1 ? Colors.green : null,
                    ),
                  ),
                );
              }).toList(),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Decision History'),
        backgroundColor: Colors.blue[600],
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _decisions.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.history,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No decisions saved yet',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Create your first SMART decision to see it here',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDecisions,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _decisions.length,
                    itemBuilder: (context, index) {
                      final decision = _decisions[index];
                      final createdAt = DateTime.parse(decision['created_at']);

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        elevation: 2,
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(16),
                          title: Text(
                            decision['title'],
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (decision['description']?.isNotEmpty ==
                                  true) ...[
                                const SizedBox(height: 8),
                                Text(
                                  decision['description'],
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Text(
                                'Created: ${createdAt.day}/${createdAt.month}/${createdAt.year}',
                                style: TextStyle(
                                  color: Colors.grey[500],
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'view') {
                                _showDecisionDetails(decision);
                              } else if (value == 'delete') {
                                _showDeleteConfirmation(decision);
                              }
                            },
                            itemBuilder: (context) => [
                              const PopupMenuItem(
                                value: 'view',
                                child: Row(
                                  children: [
                                    Icon(Icons.visibility),
                                    SizedBox(width: 8),
                                    Text('View Details'),
                                  ],
                                ),
                              ),
                              const PopupMenuItem(
                                value: 'delete',
                                child: Row(
                                  children: [
                                    Icon(Icons.delete, color: Colors.red),
                                    SizedBox(width: 8),
                                    Text('Delete',
                                        style: TextStyle(color: Colors.red)),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          onTap: () => _showDecisionDetails(decision),
                        ),
                      );
                    },
                  ),
                ),
    );
  }

  void _showDeleteConfirmation(Map<String, dynamic> decision) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Decision'),
        content: Text(
            'Are you sure you want to delete "${decision['title']}"? This action cannot be undone.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              _deleteDecision(decision['id']);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }
}
