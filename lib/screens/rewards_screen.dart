import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../database/database_helper.dart';
import '../models/reward.dart';
import '../services/app_provider.dart';

class RewardsScreen extends StatefulWidget {
  const RewardsScreen({super.key});

  @override
  State<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends State<RewardsScreen> {
  final DatabaseHelper _dbHelper = DatabaseHelper();
  List<Reward> _rewards = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRewards();
  }

  Future<void> _loadRewards() async {
    try {
      List<Reward> rewards = await _dbHelper.getRewards();
      setState(() {
        _rewards = rewards;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error loading rewards: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Rewards Catalog'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Available Rewards',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: Consumer<AppProvider>(
                      builder: (context, appProvider, child) {
                        int userPoints = appProvider.currentUser?.totalPoints ?? 0;
                        
                        return ListView.builder(
                          itemCount: _rewards.length,
                          itemBuilder: (context, index) {
                            Reward reward = _rewards[index];
                            
                            bool canAfford = userPoints >= reward.requiredPoints;
                            
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: Padding(
                                padding: const EdgeInsets.all(16.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            reward.name,
                                            style: const TextStyle(
                                              fontSize: 18,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ),
                                        Chip(
                                          label: Text(
                                            '${reward.requiredPoints} pts',
                                            style: TextStyle(
                                              color: canAfford ? Colors.white : Colors.grey,
                                            ),
                                          ),
                                          backgroundColor: 
                                              canAfford ? Colors.green : Colors.grey.shade300,
                                        ),
                                      ],
                                    ),
                                    if (reward.description != null) ...[
                                      const SizedBox(height: 8),
                                      Text(
                                        reward.description!,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(height: 12),
                                    Align(
                                      alignment: Alignment.centerRight,
                                      child: ElevatedButton(
                                        onPressed: canAfford
                                            ? () => _redeemReward(reward, userPoints)
                                            : null,
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: canAfford ? Colors.green : Colors.grey.shade300,
                                        ),
                                        child: Text(
                                          canAfford ? 'Redeem' : 'Insufficient Points',
                                          style: TextStyle(
                                            color: canAfford ? Colors.white : Colors.grey,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
    );
  }

  void _redeemReward(Reward reward, int userPoints) {
    int newPoints = userPoints - reward.requiredPoints;
    
    // For demo purposes, just show a success message
    // In a real app, you would process the actual redemption
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Reward Redeemed!'),
          content: Text(
            'Congratulations! You have redeemed "${reward.name}".\n\n'
            'Points deducted: ${reward.requiredPoints}\n'
            'Remaining points: $newPoints',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                // Update user points
                Provider.of<AppProvider>(context, listen: false)
                    .updateUserPoints(newPoints);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );
  }
}