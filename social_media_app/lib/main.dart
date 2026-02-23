// Import the core Flutter Material Design library (widgets, themes, etc.)
import 'package:flutter/material.dart';

// Import the staggered/masonry grid layout package for Pinterest-like uneven columns
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

// Main entry point of every Flutter application
void main() {
  // Launch the root widget of the app
  runApp(const MyApp());
}

// Root widget – stateless because it only configures the app (no changing state)
class MyApp extends StatelessWidget {
  // Constructor with optional key (super.key is common pattern)
  const MyApp({super.key});

  // Build method – describes the part of the UI this widget represents
  @override
  Widget build(BuildContext context) {
    // MaterialApp is the top-level widget that sets up Material Design app
    return MaterialApp(
      // Title shown in app switcher / task manager on Android/iOS
      title: 'LEKKU',
      // Hide the red "DEBUG" banner in debug builds
      debugShowCheckedModeBanner: false,
      // Global theme configuration for the entire app
      theme: ThemeData(
        // Very light gray/off-white background (Pinterest-like aesthetic)
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
        // Generate color scheme from a seed color (redAccent here)
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.redAccent),
        // Enable Material 3 design system (newer, more rounded, dynamic colors)
        useMaterial3: true,
        // Global styling for all Card widgets in the app
        cardTheme: const CardThemeData(
          // No elevation/shadow (Pinterest uses flat/minimal cards)
          elevation: 0,
          // Consistent rounded corners for every card
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
          ),
        ),
        // Default text styles for different text types
        textTheme: const TextTheme(
          // Medium body text uses near-black for good readability
          bodyMedium: TextStyle(color: Colors.black87),
        ),
      ),
      // The first screen shown when the app starts
      home: const HomeScreen(),
    );
  }
}

// Main/home screen widget – stateful because it may handle scroll, state, etc.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// State class for HomeScreen
class _HomeScreenState extends State<HomeScreen> {
  // Demo data: list of 60 fake pins with varying heights
  final List<Map<String, dynamic>> pins = List.generate(60, (i) {
    // Array of different aspect ratios to create natural-looking height variation
    final ratios = [0.65, 0.92, 1.28, 0.78, 1.12, 0.55, 1.45, 0.88, 1.05, 0.72];
    // Pick aspect ratio by cycling through the list
    final aspect = ratios[i % ratios.length];
    // Calculate image height in pixels (base width 400)
    final height = (400 * aspect).round();

    // Return a map with all pin data
    return {
      // Unique image URL using picsum.photos with seed and calculated height
      'image': 'https://picsum.photos/seed/pin${i + 1}/400/$height',
      // Cycle through 8 title prefixes and add number
      'title': [
        'Streetwear Outfit Inspo',
        'Golden Hour Vibes',
        'Clean Minimal Setup',
        'Cyberpunk Neon Art',
        'Cozy Autumn Café',
        'Japanese Street Fashion',
        'Surreal Dreamscape',
        'Vintage Camera Collection',
      ][i % 8] + ' #${i + 1}',
      // Fake username cycling every 18 items
      'user': 'creator_${(i % 18) + 1}',
      // Every 6th pin pretends to be a video
      'isVideo': i % 6 == 0,
      // Random short duration only when isVideo is true
      'duration': i % 6 == 0 ? ['0:08', '0:15', '0:22', '0:09'][i % 4] : null,
    };
  });

  // Function to navigate to profile screen
  void _goToProfile() {
    // Push new route onto navigator stack
    Navigator.push(
      context,
      // Create route to ProfileScreen
      MaterialPageRoute(builder: (_) => const ProfileScreen()),
    );
  }

  // Build method – describes the UI for this screen
  @override
  Widget build(BuildContext context) {
    // Scaffold provides basic Material Design visual layout structure
    return Scaffold(
      // SafeArea prevents content from being hidden under notch/status bar
      body: SafeArea(
        // Stack allows positioning widgets on top of each other
        child: Stack(
          children: [
            // Main scrollable area using sliver-based layout
            CustomScrollView(
              // Don't clip children that overflow (helps with overlapping elements)
              clipBehavior: Clip.none,
              // List of sliver widgets that make up the scrollable content
              slivers: [
                // Pinned red header that stays at top
                SliverPersistentHeader(
                  pinned: true,                       // Stays visible when scrolling down
                  delegate: _RedAppBarHeader(),       // Custom delegate defines content
                ),

                // Search bar header – floats in when scrolling up
                SliverPersistentHeader(
                  floating: true,                     // Shows quickly when scrolling up
                  pinned: true,                       // Stays at top when content is scrolled
                  delegate: _FloatingSearchHeader(),
                ),

                // Padding around the grid content
                SliverPadding(
                  // Horizontal padding + small vertical spacing
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  // Convert normal widget tree into a sliver
                  sliver: SliverToBoxAdapter(
                    // The masonry grid that displays all pins
                    child: MasonryGridView.count(
                      crossAxisCount: 2,              // Two columns (mobile Pinterest style)
                      mainAxisSpacing: 10,            // Gap between rows
                      crossAxisSpacing: 10,           // Gap between columns
                      shrinkWrap: true,               // Grid sizes itself to its children
                      physics: const NeverScrollableScrollPhysics(), // No inner scrolling
                      itemCount: pins.length,         // Number of items to build
                      itemBuilder: (context, index) { // Called for each item
                        final pin = pins[index];
                        return PinCard(
                          // Unique key helps Flutter match widgets during rebuilds
                          key: ValueKey(pin['image'] as String),
                          imageUrl: pin['image'] as String,
                          title: pin['title'] as String,
                          user: pin['user'] as String,
                          // Safe cast – default to false if value is null/wrong type
                          isVideo: (pin['isVideo'] as bool?) ?? false,
                          duration: pin['duration'] as String?,
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),

            // Floating profile avatar positioned in top-right corner
            Positioned(
              // Offset from top: search bar + red header height + margin
              top: 12 + 56,
              right: 16,
              child: GestureDetector(
                // Tap opens profile screen
                onTap: _goToProfile,
                child: const CircleAvatar(
                  radius: 20,                         // Size of avatar
                  backgroundColor: Colors.white,
                  child: Text(
                    'L',                              // Initial letter (can be replaced with image)
                    style: TextStyle(
                      color: Colors.redAccent,
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Custom delegate that defines the red header content and behavior
class _RedAppBarHeader extends SliverPersistentHeaderDelegate {
  // Height when fully expanded (same as collapsed since no shrink)
  @override
  double get maxExtent => 56.0;

  // Minimum height (fixed in this case)
  @override
  double get minExtent => 56.0;

  // No need to rebuild when delegate changes (static content)
  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) => false;

  // Builds the actual widget shown in the header
  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,                          // How much has been scrolled
      bool overlapsContent,
      ) {
    return Container(
      color: Colors.redAccent,                    // Brand color
      padding: const EdgeInsets.symmetric(horizontal: 16),
      alignment: Alignment.centerLeft,            // Align text to left
      child: const Text(
        'LEKKU',
        style: TextStyle(
          color: Colors.white,
          fontSize: 26,
          fontWeight: FontWeight.bold,
          letterSpacing: -0.5,
        ),
      ),
    );
  }
}

// Delegate that controls the floating/pinned search bar
class _FloatingSearchHeader extends SliverPersistentHeaderDelegate {
  @override
  double get maxExtent => 68;                     // Full height
  @override
  double get minExtent => 68;                     // Fixed height (no collapse)

  @override
  bool shouldRebuild(_) => false;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      // Semi-transparent background so content behind is slightly visible
      color: Colors.white.withOpacity(0.95),
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          color: const Color(0xFFF5F5F5),         // Light gray input background
          borderRadius: BorderRadius.circular(28),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            // Search icon on left
            const Padding(
              padding: EdgeInsets.only(left: 16, right: 12),
              child: Icon(Icons.search_rounded, color: Colors.grey, size: 22),
            ),
            // Text field takes remaining space
            const Expanded(
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Search ideas',
                  border: InputBorder.none,
                  hintStyle: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ),
            ),
            // Filter/tune icon on right
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Icon(Icons.tune_rounded, color: Colors.grey.shade700, size: 22),
            ),
          ],
        ),
      ),
    );
  }
}

// Stateful widget representing a single pin card (image + info + buttons)
class PinCard extends StatefulWidget {
  final String imageUrl;
  final String title;
  final String user;
  final bool isVideo;
  final String? duration;

  const PinCard({
    super.key,
    required this.imageUrl,
    required this.title,
    required this.user,
    this.isVideo = false,
    this.duration,
  });

  @override
  State<PinCard> createState() => _PinCardState();
}

class _PinCardState extends State<PinCard> {
  // Local state – whether this pin is currently saved/bookmarked
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Rounded image container with overlays
        ClipRRect(
          borderRadius: BorderRadius.circular(16),
          child: Stack(
            children: [
              // Network image with loading & error handling
              Image.network(
                widget.imageUrl,
                width: double.infinity,
                fit: BoxFit.cover,
                cacheWidth: 400,                      // Reduce memory usage
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return AnimatedOpacity(
                    opacity: frame == null ? 0 : 1,
                    duration: const Duration(milliseconds: 300),
                    child: child,
                  );
                },
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return AspectRatio(
                    aspectRatio: 2 / 3,
                    child: Container(color: const Color(0xFFEEEEEE)),
                  );
                },
                errorBuilder: (context, error, stackTrace) {
                  return AspectRatio(
                    aspectRatio: 2 / 3,
                    child: Container(
                      color: Colors.grey.shade300,
                      child: const Icon(Icons.broken_image, color: Colors.grey),
                    ),
                  );
                },
              ),

              // Show video badge if it's a video pin
              if (widget.isVideo)
                Positioned(
                  bottom: 10,
                  left: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.75),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 16),
                        if (widget.duration != null) ...[
                          const SizedBox(width: 4),
                          Text(
                            widget.duration!,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

              // Save / bookmark button (top-right)
              Positioned(
                top: 8,
                right: 8,
                child: GestureDetector(
                  onTap: () {
                    // Toggle saved state
                    setState(() => _saved = !_saved);
                    if (_saved) {
                      // Show brief confirmation
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Saved to your boards'),
                          duration: Duration(milliseconds: 1400),
                        ),
                      );
                    }
                  },
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      // Red when saved, semi-transparent black when not
                      color: _saved ? Colors.red : Colors.black.withOpacity(0.45),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 6,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Icon(
                      _saved ? Icons.check : Icons.add_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                ),
              ),

              // More options / ellipsis button (bottom-right)
              Positioned(
                bottom: 8,
                right: 8,
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.more_horiz_rounded, color: Colors.white, size: 18),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 8),

        // Pin title – limited to 2 lines
        Text(
          widget.title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 14.5,
            fontWeight: FontWeight.w600,
            height: 1.22,
            letterSpacing: -0.1,
          ),
        ),

        const SizedBox(height: 6),

        // Row with small avatar and username
        Row(
          children: [
            CircleAvatar(
              radius: 13,
              backgroundColor: Colors.grey.shade400,
              child: Text(
                widget.user[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.user,
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.grey.shade700,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),

        const SizedBox(height: 4),
      ],
    );
  }
}

// Profile screen – shows user info and their created pins
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  static const String username = 'Limpangog';
  static const String bio = 'Nature • Travel • Aesthetic collector';
  static const int followers = 1248;
  static const int following = 320;
  static const int pinsCount = 456;

  static final List<Map<String, dynamic>> userPins = List.generate(30, (i) {
    final ratios = [0.7, 1.0, 1.3, 0.85, 1.15, 0.6, 1.4];
    final aspect = ratios[i % ratios.length];
    final height = (400 * aspect).round();
    return {
      'image': 'https://picsum.photos/seed/userpin${i + 1}/400/$height',
      'title': 'My creation #${i + 1}',
      'user': 'limpangog',
    };
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Top app bar with back button and settings
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined, color: Colors.white),
            onPressed: () {},
          ),
        ],
      ),
      body: CustomScrollView(
        slivers: [
          // Profile header section (avatar, name, bio, stats)
          SliverToBoxAdapter(
            child: Column(
              children: [
                const SizedBox(height: 24),
                CircleAvatar(
                  radius: 54,
                  backgroundColor: Colors.white,
                  child: CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.grey.shade300,
                    child: Text(
                      username[0],
                      style: const TextStyle(
                        fontSize: 48,
                        color: Colors.redAccent,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  username,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    bio,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _buildStat('Followers', followers),
                    const SizedBox(width: 40),
                    _buildStat('Following', following),
                    const SizedBox(width: 40),
                    _buildStat('Pins', pinsCount),
                  ],
                ),
                const SizedBox(height: 32),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Created',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // User's created pins grid
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            sliver: SliverToBoxAdapter(
              child: MasonryGridView.count(
                crossAxisCount: 2,
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: userPins.length,
                itemBuilder: (context, index) {
                  final pin = userPins[index];
                  return PinCard(
                    key: ValueKey(pin['image'] as String),
                    imageUrl: pin['image'] as String,
                    title: pin['title'] as String,
                    user: pin['user'] as String,
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Helper method to create follower/following/pins stats
  Widget _buildStat(String label, int value) {
    return Column(
      children: [
        Text(
          '$value',
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade700,
          ),
        ),
      ],
    );
  }
}