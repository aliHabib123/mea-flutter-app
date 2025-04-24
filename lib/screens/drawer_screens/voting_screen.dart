import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mea_mobile/models/poll/poll_model.dart';
import 'package:mea_mobile/services/polls/polls_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/full_width_banner.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:shimmer/shimmer.dart';
import 'package:signature/signature.dart';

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

  // Save the signature
  Future<bool> _saveSignature() async {
    if (_signatureController.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please provide a signature'),
          backgroundColor: Colors.red,
        ),
      );
      return false;
    }

    final signature = await _signatureController.toPngBytes();
    setState(() {
      _signatureImage = signature;
      _hasSignature = true;
    });

    debugPrint('Signature saved: ${_signatureImage?.length} bytes');
    return true;
  }

  // Load polls from API
  Future<void> _loadPolls() async {
    try {
      setState(() {
        _isLoadingPolls = true;
        _hasError = false;
      });

      final pollPagination = await _pollsService.getPolls();

      if (mounted) {
        setState(() {
          _polls = pollPagination.polls;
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
      builder: (BuildContext context) {
        return Dialog(
          // Use square corners instead of rounded ones
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          backgroundColor: Colors.white, // Set dialog background to white
          child: Container(
            width: 500, // Make dialog even wider
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'CONFIRM YOUR VOTE',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.left,
                ),
                // const SizedBox(height: 8),
                Text(
                  'Please sign in the box below.',
                  style: GoogleFonts.poppins(fontSize: 12),
                  textAlign: TextAlign.left,
                ),
                const SizedBox(height: 16),
                Container(
                  height: 200,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.zero, // Square corners
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.zero, // Square corners
                    child: Signature(
                      controller: _signatureController,
                      backgroundColor: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                TextButton.icon(
                  onPressed: () {
                    // Clear signature
                    _signatureController.clear();
                  },
                  icon: const Icon(Icons.clear, color: Colors.red),
                  label: const Text(
                    'CLEAR',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    TextButton(
                      onPressed: () {
                        // Cancel voting
                        Navigator.of(context).pop(false);
                      },
                      child: Text(
                        'CANCEL',
                        style: GoogleFonts.poppins(
                          color: Colors.grey[700],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () async {
                        // Save signature and submit vote if signature is valid
                        if (await _saveSignature()) {
                          Navigator.of(context).pop(true);
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.meaGreen,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        'SUBMIT VOTE',
                        style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    // If user confirmed with a signature, submit the vote
    if (result == true && _hasSignature && _currentVotingPollId != null) {
      await _processVoteSubmission(_currentVotingPollId!);
    }

    // Reset current voting poll ID
    _currentVotingPollId = null;
  }

  // Process the actual vote submission (fake implementation)
  Future<void> _processVoteSubmission(int pollId) async {
    if (_selectedOptions.containsKey(pollId)) {
      final optionId = _selectedOptions[pollId]!;

      // Show loading indicator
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

      // Simulate network delay
      await Future.delayed(const Duration(seconds: 1));

      // Close loading dialog
      if (mounted) {
        Navigator.of(context).pop();
      }

      // Update state with fake success
      if (mounted) {
        setState(() {
          _votedPolls.add(pollId);

          // Update the vote count and percentage in the UI
          for (final poll in _polls) {
            if (poll.id == pollId) {
              // Get the selected option
              final selectedOption = poll.options.firstWhere(
                (option) => option.id == optionId,
              );

              // Increment vote count
              selectedOption.voteCount++;

              // Recalculate percentages for all options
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

        // Show success message
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Row(
              children: [
                const Icon(Icons.check_circle, color: Colors.white),
                const SizedBox(width: 12),
                Flexible(
                  child: Text(
                    'Your vote has been submitted successfully!',
                    style: GoogleFonts.poppins(fontWeight: FontWeight.w500),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            backgroundColor: AppTheme.meaGreen,
            duration: const Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        );
      }
    }
  }

  // Handle banner button presses
  void _handleBannerButtonPress(String buttonLink) {
    // Handle screen navigation with 'screen:' prefix
    if (buttonLink.startsWith('screen:')) {
      final screenName = buttonLink.substring(7); // Remove 'screen:' prefix

      // Navigate to the specified screen
      switch (screenName) {
        case 'about-us':
          Navigator.of(context).pushReplacementNamed('/about-us');
          break;
        case 'offers':
          Navigator.of(context).pushReplacementNamed('/offers');
          break;
        case 'services':
          Navigator.of(context).pushReplacementNamed('/services');
          break;
        // Add more screen cases as needed
        default:
          print('Unknown screen: $screenName');
      }
    }
    // Handle screen navigation with 'page:' prefix (alternative format)
    else if (buttonLink.startsWith('page:')) {
      final pageName = buttonLink.substring(5); // Remove 'page:' prefix

      // Convert page name to route path
      final routePath = '/$pageName';
      Navigator.of(context).pushReplacementNamed(routePath);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Full-width banner at the top with no rounded corners
        FullWidthBanner(
          locationSlug: 'voting',
          height: 200,
          onButtonPressed: _handleBannerButtonPress,
        ),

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
        final hasVoted = _votedPolls.contains(poll.id);
        final selectedOptionId = _selectedOptions[poll.id];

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

                    return GestureDetector(
                      onTap: () {
                        if (!hasVoted) {
                          _selectOption(poll.id, option.id);
                        }
                      },
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(vertical: 8),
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
                    );
                  }).toList(),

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
