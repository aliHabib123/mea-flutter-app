import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:mea_mobile/models/banner_model.dart';
import 'package:mea_mobile/models/poll/poll_model.dart';
import 'package:mea_mobile/services/banners/banners_service.dart';
import 'package:mea_mobile/services/polls/polls_service.dart';
import 'package:mea_mobile/theme/app_theme.dart';
import 'package:mea_mobile/widgets/mea_screen_wrapper.dart';
import 'package:shimmer/shimmer.dart';
import 'package:transparent_image/transparent_image.dart';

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
        Navigator.pushReplacementNamed(context, '/home', arguments: {'initialTabIndex': index});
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
  final BannersService _bannersService = BannersService();
  
  // Polls data
  List<PollModel> _polls = [];
  bool _isLoadingPolls = true;
  bool _hasError = false;
  String _errorMessage = '';
  
  // Selected options (for tracking user's selections)
  final Map<int, int> _selectedOptions = {}; // Map of pollId to optionId
  final Set<int> _votedPolls = {}; // Set of pollIds that the user has already voted on
  
  @override
  void initState() {
    super.initState();
    _loadPolls();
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
  
  // Submit vote
  Future<void> _submitVote(int pollId) async {
    // Check if an option is selected
    if (_selectedOptions.containsKey(pollId)) {
      final optionId = _selectedOptions[pollId]!;
      
      try {
        final success = await _pollsService.submitVote(pollId, optionId);
        
        if (mounted && success) {
          setState(() {
            _votedPolls.add(pollId);
            
            // Update the vote count and percentage in the UI
            for (final poll in _polls) {
              if (poll.id == pollId) {
                // Get the selected option
                final selectedOption = poll.options.firstWhere((option) => option.id == optionId);
                
                // Increment vote count
                selectedOption.voteCount++;
                
                // Recalculate percentages for all options
                final totalVotes = poll.options.fold<int>(0, (sum, option) => sum + option.voteCount);
                for (final option in poll.options) {
                  option.votePercentage = totalVotes > 0 
                      ? (option.voteCount / totalVotes) * 100 
                      : 0.0;
                }
              }
            }
          });
          
          // Show success message
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Vote submitted successfully!')),
          );
        }
      } catch (e) {
        // Show error message
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Failed to submit vote: $e')),
          );
        }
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
      print('Navigating to route: $routePath');

      // Navigate to the specified page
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
                  child: _isLoadingPolls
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
                for (int i = 0; i < 3; i++) ...
                  [
                    Container(
                      height: 40,
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      color: Colors.white,
                    ),
                  ],
                
                // Vote button
                const SizedBox(height: 8),
                Container(
                  height: 40,
                  width: 100,
                  color: Colors.white,
                ),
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
          Icon(
            Icons.error_outline,
            size: 60,
            color: Colors.grey[400],
          ),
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
          Icon(
            Icons.how_to_vote_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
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
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.grey[500],
            ),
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
                  if (poll.description != null && poll.description!.isNotEmpty) ...
                    [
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
                                  color: isSelected ? AppTheme.meaGreen : Colors.grey[400]!,
                                  width: 2,
                                ),
                                color: isSelected ? AppTheme.meaGreen : Colors.transparent,
                              ),
                              child: isSelected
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
                  if (!hasVoted) ...
                    [
                      ElevatedButton(
                        onPressed: selectedOptionId != null
                            ? () => _submitVote(poll.id)
                            : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.meaGreen,
                          foregroundColor: Colors.white,
                          disabledBackgroundColor: AppTheme.meaGreen,
                          disabledForegroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 32),
                          textStyle: GoogleFonts.poppins(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 1.2,
                          ),
                        ),
                        child: const Text('VOTE'),
                      ),
                    ]
                  else ...
                    [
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

// Custom full-width banner with no rounded corners
class FullWidthBanner extends StatefulWidget {
  final String locationSlug;
  final double height;
  final Function(String)? onButtonPressed;

  const FullWidthBanner({
    super.key,
    required this.locationSlug,
    this.height = 200.0,
    this.onButtonPressed,
  });

  @override
  State<FullWidthBanner> createState() => _FullWidthBannerState();
}

class _FullWidthBannerState extends State<FullWidthBanner> {
  final BannersService _bannersService = BannersService();
  List<BannerModel> _banners = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadBanners();
  }

  Future<void> _loadBanners() async {
    try {
      setState(() {
        _isLoading = true;
        _hasError = false;
      });

      final banners = await _bannersService.getBannersByLocation(
        widget.locationSlug,
      );

      if (mounted) {
        setState(() {
          _banners = banners;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = 'Failed to load banners: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return _buildLoadingState();
    }

    if (_hasError) {
      return _buildErrorState();
    }

    if (_banners.isEmpty) {
      return SizedBox(height: widget.height);
    }

    return _buildBannerSlider();
  }

  Widget _buildLoadingState() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Container(
        width: double.infinity,
        height: widget.height,
        color: Colors.white,
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      width: double.infinity,
      height: widget.height,
      color: Colors.grey[200],
      child: Center(
        child: Text(
          _errorMessage,
          style: GoogleFonts.poppins(
            fontSize: 14,
            color: Colors.grey[600],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  Widget _buildBannerSlider() {
    return CarouselSlider.builder(
      itemCount: _banners.length,
      options: CarouselOptions(
        height: widget.height,
        viewportFraction: 1.0, // Full width
        enlargeCenterPage: false,
        autoPlay: false, // Disabled auto-slide
        scrollPhysics: const BouncingScrollPhysics(),
        pageSnapping: true,
      ),
      itemBuilder: (BuildContext context, int index, int realIndex) {
        return _buildBannerItem(_banners[index]);
      },
    );
  }

  Widget _buildBannerItem(BannerModel banner) {
    return Container(
      width: MediaQuery.of(context).size.width,
      height: widget.height,
      margin: EdgeInsets.zero, // No margin
      child: Stack(
        fit: StackFit.expand,
        children: [
          // Image with no rounded corners
          FadeInImage.memoryNetwork(
            placeholder: kTransparentImage,
            image: banner.imageUrl,
            fit: BoxFit.cover,
            width: double.infinity,
            height: widget.height,
          ),
          
          // Banner content (title, subtitle, button)
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Title
                if (banner.title != null && banner.title!.isNotEmpty)
                  Text(
                    banner.title!,
                    style: GoogleFonts.poppins(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 3,
                          color: Colors.black.withOpacity(0.5),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                
                // Subtitle
                if (banner.subtitle != null && banner.subtitle!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text(
                    banner.subtitle!,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.white,
                      shadows: [
                        Shadow(
                          offset: const Offset(1, 1),
                          blurRadius: 2,
                          color: Colors.black.withOpacity(0.5),
                        ),
                      ],
                    ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                
                // Button
                if (banner.button != null && banner.button!.isNotEmpty && 
                    banner.buttonLink != null && banner.buttonLink!.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      if (widget.onButtonPressed != null) {
                        widget.onButtonPressed!(banner.buttonLink!);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.meaGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      textStyle: GoogleFonts.poppins(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(banner.button!.toUpperCase()),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
