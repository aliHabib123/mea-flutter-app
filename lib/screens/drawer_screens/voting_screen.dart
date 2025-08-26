import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/poll/poll_model.dart';
import 'package:mea_mobile/services/polls/polls_service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:mea_mobile/theme/app_theme.dart';

import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:shimmer/shimmer.dart';
import 'package:signature/signature.dart';
import 'package:another_flushbar/flushbar.dart';

class VotingScreen extends StatelessWidget {
  const VotingScreen({super.key});

  // Static method to get just the content without the wrapper
  // This is used by the ShellScreen to avoid duplicate navigation elements
  static Widget getContent() {
    return const VotingScreenContent();
  }

  @override
  Widget build(BuildContext context) {
    return MEAScreenWrapper(
      title: 'VOTING',
      selectedIndex: 0,
      onBottomNavItemTapped: (index) {
        // Use pushReplacementNamed to maintain navigation pattern
        Navigator.pushReplacementNamed(
          context,
          '/home',
          arguments: {'initialTabIndex': index},
        );
      },
      child: getContent(),
    );
  }
}

class VotingScreenContent extends StatefulWidget {
  const VotingScreenContent({super.key});

  @override
  State<VotingScreenContent> createState() => _VotingScreenContentState();
}

class _VotingScreenContentState extends State<VotingScreenContent> {
  // Services
  final PollsService _pollsService = PollsService();

  // Signature controller
  final SignatureController _signatureController = SignatureController(
    penStrokeWidth: 3,
    penColor: Colors.black,
    exportBackgroundColor: Colors.white,
  );

  // Signature data
  Uint8List? _signatureImage;
  bool _hasSignature = false;

  // Polls data
  List<PollModel> _polls = [];
  bool _isLoadingPolls = true;
  bool _hasError = false;
  String _errorMessage = '';

  // Selected options (for tracking user's selections)
  final Map<int, int> _selectedOptions = {}; // Map of pollId to optionId
  final Set<int> _votedPolls =
      {}; // Set of pollIds that the user has already voted on

  // Current poll being voted on
  int? _currentVotingPollId;

  @override
  void initState() {
    super.initState();
    _loadPolls();
  }

  @override
  void dispose() {
    // Dispose of the signature controller
    _signatureController.dispose();
    super.dispose();
  }

  // Clear the signature
  void _clearSignature() {
    setState(() {
      _signatureController.clear();
      _signatureImage = null;
      _hasSignature = false;
    });
  }

  // This method has been removed as its functionality is now integrated into _showSignatureDialog

  // This method was removed as it's no longer needed

  // Helper method to show loading indicator
  void _showLoadingIndicator() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(AppTheme.meaGreen),
          ),
        );
      },
    );
  }

  // Helper method to dismiss loading indicator
  void _dismissLoadingIndicator() {
    Navigator.of(context).pop();
  }

  // Load polls from API
  Future<void> _loadPolls() async {
    try {
      setState(() {
        _isLoadingPolls = true;
        _hasError = false;
      });

      final pollPagination = await _pollsService.getPolls();

      // Prepare selected options and voted polls from API response
      final loadedPolls = pollPagination.polls;
      final selectedOptions = <int, int>{};
      final votedPolls = <int>{};
      for (final poll in loadedPolls) {
        if (poll.userHasVoted) {
          votedPolls.add(poll.id);
        }
        if (poll.userSelectedOptionId != null) {
          selectedOptions[poll.id] = poll.userSelectedOptionId!;
        }
      }

      if (mounted) {
        setState(() {
          _polls = loadedPolls;
          _selectedOptions.clear();
          _selectedOptions.addAll(selectedOptions);
          _votedPolls.clear();
          _votedPolls.addAll(votedPolls);
          _isLoadingPolls = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoadingPolls = false;
          _hasError = true;
          _errorMessage = 'Failed to load polls: $e';
        });
      }
    }
  }

  // Handle option selection
  void _selectOption(int pollId, int optionId) {
    // Only allow selection if the user hasn't voted yet
    if (!_votedPolls.contains(pollId)) {
      setState(() {
        _selectedOptions[pollId] = optionId;
      });
    }
  }

  // Show signature dialog for voting
  Future<void> _showSignatureDialog(int pollId) async {
    // Store the current poll ID being voted on
    _currentVotingPollId = pollId;

    // Reset signature state
    _clearSignature();

    // Show dialog with signature pad
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          insetPadding: EdgeInsets.zero, // Remove default dialog margins!
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          backgroundColor: Colors.white,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final screenWidth = MediaQuery.of(context).size.width;
              final dialogWidth = screenWidth * 0.98; // 98% of screen width
              final maxDialogWidth = 600.0;
              return Container(
                width: screenWidth < 700 ? dialogWidth : maxDialogWidth,
                padding: const EdgeInsets.only(top: 16, bottom: 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'CONFIRM YOUR VOTE',
                      style: GoogleFonts.poppins(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Please sign in the box below.',
                      style: GoogleFonts.poppins(fontSize: 12),
                    ),
                    const SizedBox(height: 16),
                    Container(
                      height: 500,
                      width: double.infinity, // This will now fill the dialog
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.zero,
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.zero,
                        child: Signature(
                          controller: _signatureController,
                          backgroundColor: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton.icon(
                      onPressed: () => _signatureController.clear(),
                      icon: const Icon(Icons.clear, color: Colors.red),
                      label: const Text(
                        'CLEAR',
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.of(context).pop(false),
                          child: Text(
                            'CANCEL',
                            style: GoogleFonts.poppins(
                              color: Colors.grey[700],
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            if (_signatureController.isEmpty) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Please provide a signature'),
                                  backgroundColor: Colors.red,
                                ),
                              );
                              return;
                            }
                            Navigator.of(context).pop(true);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.meaGreen,
                            foregroundColor: Colors.white,
                          ),
                          child: Text(
                            'SUBMIT VOTE',
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    // If user confirmed with a signature, process it and submit the vote
    if (result == true && _currentVotingPollId != null) {
      // Process the signature after dialog is closed
      final signature = await _signatureController.toPngBytes();

      // Check if still mounted after async operation
      if (!mounted) return;

      setState(() {
        _signatureImage = signature;
        _hasSignature = true;
      });

      debugPrint('Signature saved: ${_signatureImage?.length} bytes');

      // Only proceed with vote submission if we have a valid signature
      if (_hasSignature) {
        await _processVoteSubmission(_currentVotingPollId!);
      }
    }

    // Reset current voting poll ID
    _currentVotingPollId = null;
  }

  // Process the actual vote submission (fake implementation)
  Future<String?> _getUserIdFromPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString('user_data');
    if (userData != null) {
      final userMap = jsonDecode(userData);
      if (userMap is Map && userMap['id'] != null) {
        return userMap['id'].toString();
      }
    }
    return null;
  }

  Future<void> _processVoteSubmission(int pollId) async {
    if (!_selectedOptions.containsKey(pollId)) return;
    final optionId = _selectedOptions[pollId]!;

    _showLoadingIndicator();
    bool success = false;
    String errorMessage = '';
    try {
      // Get user id from SharedPreferences as user_identifier
      final userIdentifier = await _getUserIdFromPrefs();
      if (userIdentifier == null) {
        throw Exception('User ID not found. Please log in again.');
      }
      
      // Include signature in the API call if it exists
      success = await _pollsService.submitVote(
        pollId,
        optionId,
        userIdentifier,
        signature: _signatureImage,
      );
      
      if (kDebugMode) {
        print('Vote submitted with signature: ${_signatureImage != null ? '${_signatureImage!.length} bytes' : 'no signature'}');
      }
    } catch (e) {
      errorMessage = e.toString();
    } finally {
      if (mounted) _dismissLoadingIndicator();
    }

    if (!mounted) return;

    if (success) {
      setState(() {
        _votedPolls.add(pollId);
        // Update the vote count and percentage in the UI
        for (final poll in _polls) {
          if (poll.id == pollId) {
            final selectedOption = poll.options.firstWhere(
              (option) => option.id == optionId,
            );
            selectedOption.voteCount++;
            final totalVotes = poll.options.fold<int>(
              0,
              (sum, option) => sum + option.voteCount,
            );
            for (final option in poll.options) {
              option.votePercentage =
                  totalVotes > 0 ? (option.voteCount / totalVotes) * 100 : 0;
            }
          }
        }
      });
      Flushbar(
        icon: const Icon(Icons.check_circle, color: Colors.white),
        backgroundColor: AppTheme.meaGreen,
        duration: const Duration(seconds: 3),
        flushbarPosition: FlushbarPosition.TOP,
        margin: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(8),
        messageText: Text(
          'Your vote has been submitted successfully!',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ).show(context);
    } else {
      Flushbar(
        icon: const Icon(Icons.error, color: Colors.white),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
        flushbarPosition: FlushbarPosition.TOP,
        margin: const EdgeInsets.all(16),
        borderRadius: BorderRadius.circular(8),
        messageText: Text(
          errorMessage.isNotEmpty
              ? errorMessage
              : 'Failed to submit vote. Please try again.',
          style: GoogleFonts.poppins(
            fontWeight: FontWeight.w500,
            color: Colors.white,
          ),
        ),
      ).show(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Main content
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Polls content
                Expanded(
                  child:
                      _isLoadingPolls
                          ? _buildLoadingState()
                          : _hasError
                          ? _buildErrorState()
                          : _polls.isEmpty
                          ? _buildEmptyState()
                          : _buildPollsList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 100),
      ],
    );
  }

  // Loading state for polls
  Widget _buildLoadingState() {
    return ListView.builder(
      itemCount: 3,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemBuilder: (context, index) {
        return Shimmer.fromColors(
          baseColor: Colors.grey[300]!,
          highlightColor: Colors.grey[100]!,
          child: Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey[200]!),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Question
                Container(
                  height: 24,
                  width: double.infinity,
                  color: Colors.white,
                ),
                const SizedBox(height: 16),

                // Options
                for (int i = 0; i < 3; i++) ...[
                  Container(
                    height: 40,
                    width: double.infinity,
                    margin: const EdgeInsets.only(bottom: 8),
                    color: Colors.white,
                  ),
                ],

                // Vote button
                const SizedBox(height: 8),
                Container(height: 40, width: 100, color: Colors.white),
              ],
            ),
          ),
        );
      },
    );
  }

  // Error state
  Widget _buildErrorState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error_outline, size: 60, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            _errorMessage,
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _loadPolls,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.meaGreen,
              foregroundColor: Colors.white,
            ),
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  // Empty state
  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.how_to_vote_outlined, size: 80, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No active polls available',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[600],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Check back later for new polls',
            style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  // Polls list
  Widget _buildPollsList() {
    return ListView.builder(
      itemCount: _polls.length,
      padding: const EdgeInsets.symmetric(vertical: 16),
      itemBuilder: (context, index) {
        final poll = _polls[index];
        // Use PollModel fields for more accurate state
        final hasVoted = poll.userHasVoted || _votedPolls.contains(poll.id);
        final selectedOptionId =
            _selectedOptions[poll.id] ?? poll.userSelectedOptionId;

        // Add separator before all polls except the first one
        final isNotFirstPoll = index > 0;

        return Column(
          children: [
            // Add separator line before each poll (except the first one)
            if (isNotFirstPoll)
              Container(
                height: 2,
                color: Colors.black,
                margin: const EdgeInsets.only(bottom: 24),
              ),

            // Poll content
            Container(
              margin: const EdgeInsets.only(bottom: 24),
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Question
                  Text(
                    poll.question,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),

                  // Description (if available)
                  if (poll.description != null &&
                      poll.description!.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Text(
                      poll.description!,
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  // Options
                  ...poll.options.map((option) {
                    final isSelected = selectedOptionId == option.id;
                    final hasResults = hasVoted || poll.showResults;

                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        splashFactory: InkRipple.splashFactory,
                        splashColor: AppTheme.meaGreen.withAlpha(20),
                        highlightColor: Colors.transparent,
                        onTap: () {
                          if (!hasVoted) {
                            _selectOption(poll.id, option.id);
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          width: double.infinity,
                          child: Row(
                            children: [
                              // Radio button
                              Container(
                                width: 24,
                                height: 24,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(
                                    color:
                                        isSelected
                                            ? AppTheme.meaGreen
                                            : Colors.grey[400]!,
                                    width: 2,
                                  ),
                                  color:
                                      isSelected
                                          ? AppTheme.meaGreen
                                          : Colors.transparent,
                                ),
                                child:
                                    isSelected
                                        ? const Center(
                                          child: Icon(
                                            Icons.check,
                                            size: 16,
                                            color: Colors.white,
                                          ),
                                        )
                                        : null,
                              ),
                              const SizedBox(width: 12),

                              // Option text and votes
                              Expanded(
                                child: Row(
                                  children: [
                                    Text(
                                      option.text.toUpperCase(),
                                      style: GoogleFonts.poppins(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),

                                    // Show votes count if voted or showResults is true
                                    if (hasResults) ...[
                                      const SizedBox(width: 8),
                                      Text(
                                        option.voteCount > 0
                                            ? '${option.voteCount} ${option.voteCount == 1 ? 'Vote' : 'Votes'}'
                                            : '0 Votes',
                                        style: GoogleFonts.poppins(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                          color: AppTheme.meaGreen,
                                        ),
                                      ),
                                    ],

                                    // Add spacer to push content to the left
                                    const Spacer(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }),

                  // Vote button
                  const SizedBox(height: 16),
                  if (!hasVoted) ...[
                    ElevatedButton(
                      onPressed:
                          selectedOptionId != null
                              ? () => _showSignatureDialog(poll.id)
                              : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaGreen,
                        foregroundColor: Colors.white,
                        disabledBackgroundColor: AppTheme.meaGreen,
                        disabledForegroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          vertical: 12,
                          horizontal: 32,
                        ),
                        textStyle: GoogleFonts.poppins(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1.2,
                        ),
                      ),
                      child: const Text('VOTE'),
                    ),
                  ] else ...[
                    Text(
                      'Thank you for voting!',
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: AppTheme.meaGreen,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
