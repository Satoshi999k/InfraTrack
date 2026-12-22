part of '../main.dart';

bool isVideoAdvisoryMedia(String? mediaKind, String? mediaUrl) {
  final kind = (mediaKind ?? '').trim().toLowerCase();
  final extension =
      Uri.tryParse(mediaUrl ?? '')?.path.split('.').last.toLowerCase() ?? '';
  return kind == 'video' ||
      const {'mp4', 'mov', 'm4v', 'webm', 'mkv'}.contains(extension);
}

bool isRotatingAdvisoryMedia(String? mediaKind, String? mediaUrl) {
  if (mediaUrl == null || mediaUrl.trim().isEmpty) return false;
  final kind = (mediaKind ?? '').trim().toLowerCase();
  final extension =
      Uri.tryParse(mediaUrl)?.path.split('.').last.toLowerCase() ?? '';
  if (isVideoAdvisoryMedia(mediaKind, mediaUrl)) return false;
  if (kind == 'gif' || kind == 'photo' || kind == 'image') return true;
  return kind.isEmpty &&
      const {'gif', 'jpg', 'jpeg', 'png', 'webp', 'avif'}.contains(extension);
}

List<Map<String, dynamic>> featuredNewsCarouselAdvisories(
  Iterable<Map<String, dynamic>> advisories,
) => advisories
    .where((advisory) {
      final featured = advisory['featured_in_news'];
      if (featured != true && featured != 1 && featured != '1') return false;
      return isRotatingAdvisoryMedia(
        advisory['media_kind'] as String?,
        publicMediaUrl(advisory['media_url'] as String?),
      );
    })
    .take(5)
    .toList();

String _newsDate(String? value) {
  final date = DateTime.tryParse(value ?? '')?.toLocal();
  if (date == null) return '';
  final now = DateTime.now();
  final dateOnly = DateTime(date.year, date.month, date.day);
  final today = DateTime(now.year, now.month, now.day);
  final dayLabel = switch (today.difference(dateOnly).inDays) {
    0 => 'Today',
    1 => 'Yesterday',
    _ => '${_newsMonth(date.month)} ${date.day}',
  };
  final hour = date.hour == 0
      ? 12
      : date.hour > 12
      ? date.hour - 12
      : date.hour;
  final minute = date.minute.toString().padLeft(2, '0');
  return '$dayLabel  ·  $hour:$minute ${date.hour >= 12 ? 'PM' : 'AM'}';
}

String _newsMonth(int month) => const [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
][month - 1];

const _advisoryCommentReportReasons = <Map<String, String>>[
  {'value': 'harassment', 'label': 'Harassment or bullying'},
  {'value': 'hate_or_slurs', 'label': 'Hate speech or slurs'},
  {'value': 'threats', 'label': 'Threats or violence'},
  {'value': 'sexual_content', 'label': 'Sexual or graphic content'},
  {'value': 'spam', 'label': 'Spam or scams'},
  {'value': 'other', 'label': 'Other'},
];

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  static const _initialIssueLimit = 10;

  final _pageController = PageController();
  Timer? _rotationTimer;
  int _currentPage = 0;
  String _selectedReportCategory = 'All';
  String _selectedAdvisoryCategory = 'All';
  bool _showAllIssues = false;
  List<Map<String, dynamic>> _advisories = [];
  List<Map<String, dynamic>> _issues = [];
  List<Map<String, dynamic>> _myReports = [];
  bool _loading = true;
  String? _loadError;
  int _loadRequestId = 0;

  Future<void> refresh() => _loadNews();

  @override
  void initState() {
    super.initState();
    _loadNews();
    _rotationTimer = Timer.periodic(const Duration(seconds: 7), (_) {
      if (!mounted ||
          !_pageController.hasClients ||
          _stories.length < 2 ||
          WidgetsBinding.instance.lifecycleState != AppLifecycleState.resumed) {
        return;
      }
      final shell = context.findAncestorStateOfType<_MainShellState>();
      if (shell != null && shell.index != 3) return;
      _pageController.animateToPage(
        (_currentPage + 1) % _stories.length,
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeOutCubic,
      );
    });
  }

  Future<void> _loadNews() async {
    final requestId = ++_loadRequestId;
    try {
      final results = await Future.wait([
        ApiService.advisories(),
        ApiService.issues(verifiedOnly: true),
        ApiService.reports(),
      ]);
      if (!mounted || requestId != _loadRequestId) return;
      setState(() {
        _advisories = results[0];
        _issues = results[1];
        _myReports = results[2];
        _currentPage = 0;
        _loading = false;
        _loadError = null;
      });
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_pageController.hasClients) _pageController.jumpToPage(0);
      });
    } catch (_) {
      if (mounted && requestId == _loadRequestId) {
        setState(() {
          _loading = false;
          _loadError = 'Could not load city updates from the server.';
        });
      }
    }
  }

  List<({String image, String title, String subtitle, String date})>
  get _stories => featuredNewsCarouselAdvisories(_advisories).map((advisory) {
    final mediaUrl = publicMediaUrl(advisory['media_url'] as String?);
    return (
      image: mediaUrl!,
      title: advisory['title'] as String? ?? 'City advisory',
      subtitle: _advisoryType(advisory['type'] as String?),
      date: _newsDate(
        advisory['published_at']?.toString() ??
            advisory['created_at']?.toString(),
      ),
    );
  }).toList();

  String _advisoryType(String? type) => switch (type?.toLowerCase()) {
    'alert' => 'Advertisement',
    'maint' => 'Maintenance advisory',
    _ => 'City announcement',
  };

  List<Map<String, dynamic>> get _visibleIssues => _issues.where((issue) {
    final status = (issue['status'] as String? ?? '').toLowerCase().trim();
    final category = issue['category'] as String? ?? '';
    if (!const {
      'verified by inspector',
      'approved',
      'in progress',
      'resolved',
    }.contains(status)) {
      return false;
    }
    return switch (_selectedReportCategory) {
      'Roads' => normalizeReportCategory(category) == 'Roads',
      'Public Buildings' =>
        normalizeReportCategory(category) == 'Public Buildings',
      'Streetlights' => normalizeReportCategory(category) == 'Streetlights',
      'Electric Poles' => normalizeReportCategory(category) == 'Electric Poles',
      'Drainage' => normalizeReportCategory(category) == 'Drainage',
      'Resolved' => status == 'resolved',
      _ => true,
    };
  }).toList();

  List<Map<String, dynamic>> get _visibleAdvisories =>
      _advisories.where((advisory) {
        final type = (advisory['type'] as String? ?? '').toLowerCase();
        return switch (_selectedAdvisoryCategory) {
          'Advertisement' => type == 'alert' || type == 'advertisement',
          'Maintenance' => type == 'maint',
          'Announcements' => type != 'alert' && type != 'maint',
          _ => true,
        };
      }).toList();

  @override
  void dispose() {
    _rotationTimer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PageEntrance(
    child: Builder(
      builder: (context) {
        final visibleIssues = _visibleIssues;
        final visibleAdvisories = _visibleAdvisories;
        final displayedIssues = _showAllIssues
            ? visibleIssues
            : visibleIssues.take(_initialIssueLimit).toList();
        return AppScroll(
          onRefresh: _loadNews,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppHeader(
                eyebrow: 'MATI CITY · COMMUNITY INFORMATION',
                title: AppLocalizations.of(context).cityUpdates,
                subtitle:
                    'Local reports and official notices, all in one place.',
              ),
              if (!_loading && _stories.isNotEmpty)
                _NewsHeroCarousel(
                  stories: _stories,
                  controller: _pageController,
                  currentPage: _currentPage,
                  onPageChanged: (page) => setState(() => _currentPage = page),
                ),
              if (!_loading && _stories.isEmpty)
                const _NewsFeaturePlaceholder(),
              const SizedBox(height: 14),
              _NewsSectionHeading(
                eyebrow: 'COMMUNITY FEED',
                title: AppLocalizations.of(context).reportUpdates,
                count: _loading ? null : visibleIssues.length,
                icon: Icons.location_city_outlined,
              ),
              const SizedBox(height: 5),
              _NewsFilterBar(
                selectedCategory: _selectedReportCategory,
                categories: const [
                  'All',
                  'Roads',
                  'Public Buildings',
                  'Streetlights',
                  'Electric Poles',
                  'Drainage',
                  'Resolved',
                ],
                onCategorySelected: (category) => setState(() {
                  _selectedReportCategory = category;
                  _showAllIssues = false;
                }),
              ),
              const SizedBox(height: 18),
              if (_loading)
                const _NewsPageSkeleton()
              else if (_loadError != null)
                LoadErrorPanel(message: _loadError!, onRetry: _loadNews)
              else ...[
                if (visibleIssues.isEmpty)
                  _NewsEmptyState(
                    icon: Icons.inbox_outlined,
                    title: _issues.isEmpty
                        ? 'No verified report updates yet'
                        : 'No reports in this category',
                    message: _issues.isEmpty
                        ? 'Reports appear here after the city team verifies them.'
                        : 'Choose another category to see more local report updates.',
                  ),
                for (final issue in displayedIssues)
                  _ReportUpdateCard(
                    icon: _issueIcon(issue),
                    category: issue['category'] as String? ?? '',
                    title: issue['title'] as String? ?? 'Infrastructure report',
                    body:
                        '${issue['status'] ?? 'Reported'} · ${issue['location'] ?? 'Mati City'}',
                    color: _issueColor(issue),
                    status: issue['status'] as String? ?? 'Reported',
                    location: issue['location'] as String? ?? 'Mati City',
                    date: _newsDate(issue['created_at']?.toString()),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => MyReportDetailsPage(
                          report: _reportDetailsFromApi(issue),
                          canReply: _canReplyToIssue(issue, _myReports),
                        ),
                      ),
                    ),
                  ),
                if (!_showAllIssues &&
                    visibleIssues.length > _initialIssueLimit)
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2, bottom: 18),
                      child: TextButton.icon(
                        key: const ValueKey('seeAllReportUpdates'),
                        onPressed: () => setState(() => _showAllIssues = true),
                        icon: const Icon(Icons.expand_more_rounded),
                        label: Text(
                          'See all previous reports (${visibleIssues.length - _initialIssueLimit})',
                        ),
                        style: TextButton.styleFrom(
                          foregroundColor: Theme.of(context)
                              .colorScheme
                              .onSurface,
                          textStyle: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ),
                  ),
                _NewsSectionHeading(
                  eyebrow: 'OFFICIAL BULLETINS',
                  title: AppLocalizations.of(context).cityAdvisories,
                  count: _visibleAdvisories.length,
                  icon: Icons.campaign_outlined,
                ),
                const SizedBox(height: 5),
                _NewsFilterBar(
                  selectedCategory: _selectedAdvisoryCategory,
                  categories: const [
                    'All',
                    'Advertisement',
                    'Maintenance',
                    'Announcements',
                  ],
                  onCategorySelected: (category) =>
                      setState(() => _selectedAdvisoryCategory = category),
                  isAdvisory: true,
                ),
                const SizedBox(height: 12),
                if (visibleAdvisories.isEmpty)
                  _NewsEmptyState(
                    icon: Icons.notifications_none_rounded,
                    title: _advisories.isEmpty
                        ? 'No current advisories'
                        : 'No advisories in this category',
                    message: _advisories.isEmpty
                        ? 'Official notices from the LGU will appear here when published.'
                        : 'Try another advisory type to see more official updates.',
                  )
                else
                  for (var index = 0; index < visibleAdvisories.length; index++)
                    _PublicAdvisoryCard(
                      key: ValueKey(
                        'advisory-${visibleAdvisories[index]['id']}',
                      ),
                      advisory: visibleAdvisories[index],
                      showSeparator: index < visibleAdvisories.length - 1,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => AdvisoryDetailsPage(
                            advisory: visibleAdvisories[index],
                          ),
                        ),
                      ),
                    ),
              ],
            ],
          ),
        );
      },
    ),
  );

  Color _issueColor(Map<String, dynamic> issue) {
    switch ((issue['severity'] as String? ?? '').toLowerCase()) {
      case 'critical':
        return red;
      case 'high':
        return clay;
      case 'medium':
        return amber;
      default:
        return teal;
    }
  }

  IconData _issueIcon(Map<String, dynamic> issue) {
    switch ((issue['category'] as String? ?? '').toLowerCase()) {
      case 'public buildings':
      case 'public building':
        return Icons.apartment_rounded;
      case 'drainage':
        return Icons.water_damage_outlined;
      case 'lighting':
      case 'streetlights':
        return Icons.lightbulb_outline;
      case 'electric poles':
      case 'electric pole':
        return Icons.electric_bolt_rounded;
      default:
        return Icons.construction;
    }
  }
}

class _NewsPageSkeleton extends StatelessWidget {
  const _NewsPageSkeleton();

  @override
  Widget build(BuildContext context) => SkeletonShimmer(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const ReportFeedSkeleton(count: 3, animated: false),
        const SizedBox(height: 14),
        const Row(
          children: [
            SkeletonBlock(height: 38, width: 38, radius: 13),
            SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBlock(height: 9, width: 106, radius: 5),
                  SizedBox(height: 5),
                  SkeletonBlock(height: 17, width: 138, radius: 7),
                ],
              ),
            ),
            SkeletonBlock(height: 26, width: 30, radius: 13),
          ],
        ),
        const SizedBox(height: 13),
        const Row(
          children: [
            SkeletonBlock(height: 36, width: 72, radius: 18),
            SizedBox(width: 8),
            SkeletonBlock(height: 36, width: 98, radius: 18),
            SizedBox(width: 8),
            SkeletonBlock(height: 36, width: 112, radius: 18),
          ],
        ),
        const SizedBox(height: 13),
        const NewsFeedSkeleton(count: 2, animated: false),
      ],
    ),
  );
}

class _NewsSectionHeading extends StatelessWidget {
  const _NewsSectionHeading({
    required this.eyebrow,
    required this.title,
    required this.count,
    required this.icon,
  });

  final String eyebrow;
  final String title;
  final int? count;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: teal.withValues(alpha: .11),
          borderRadius: BorderRadius.circular(13),
        ),
        child: Icon(icon, color: teal, size: 20),
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              eyebrow,
              style: TextStyle(
                color: Theme.of(context).brightness == Brightness.dark
                    ? Theme.of(context).colorScheme.primary
                    : teal,
                fontSize: 8.5,
                letterSpacing: .9,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: infraHeading(
                color: Theme.of(context).brightness == Brightness.dark
                    ? infraDarkText
                    : navy,
                fontSize: 16,
                weight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
      Container(
        constraints: const BoxConstraints(minWidth: 30, minHeight: 26),
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Theme.of(context).brightness == Brightness.dark
              ? infraDarkControl
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Theme.of(context).brightness == Brightness.dark
                ? infraDarkBorder
                : line,
          ),
        ),
        child: count == null
            ? const SkeletonBlock(height: 11, width: 11, radius: 6)
            : Text(
                '$count',
                style: TextStyle(
                  color: Theme.of(context).brightness == Brightness.dark
                      ? infraDarkText
                      : navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
      ),
    ],
  );
}

class _NewsFeaturePlaceholder extends StatelessWidget {
  const _NewsFeaturePlaceholder();

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    height: 176,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      gradient: const LinearGradient(
        colors: [deepNavy, teal],
        begin: Alignment.bottomLeft,
        end: Alignment.topRight,
      ),
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Row(
      children: [
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'YOUR COMMUNITY, IN FOCUS',
                style: TextStyle(
                  color: Color(0xFFB9E0E2),
                  fontSize: 9,
                  letterSpacing: .9,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Stay informed.\nMake a difference.',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: 6),
              Text(
                'Updates from around Mati City.',
                style: TextStyle(color: Colors.white70, fontSize: 10.5),
              ),
            ],
          ),
        ),
        SizedBox(width: 10),
        Icon(Icons.location_city_rounded, color: Color(0x667FE0D2), size: 50),
      ],
    ),
  );
}

class _NewsEmptyState extends StatelessWidget {
  const _NewsEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(16, 17, 16, 17),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: teal.withValues(alpha: .1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: teal, size: 21),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: infraHeading(
                    color: theme.colorScheme.onSurface,
                    fontSize: 13,
                    weight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  message,
                  style: TextStyle(
                    color: infraMutedTextColor(context),
                    fontSize: 10.5,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ReportUpdateCard extends StatelessWidget {
  const _ReportUpdateCard({
    required this.icon,
    required this.category,
    required this.title,
    required this.body,
    required this.color,
    required this.date,
    this.status,
    this.location,
    required this.onTap,
  });

  final IconData icon;
  final String category;
  final String title;
  final String body;
  final Color color;
  final String date;
  final String? status;
  final String? location;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = infraMutedTextColor(context);
    return Semantics(
      button: true,
      label: 'Open report details for $title',
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: navy.withValues(alpha: .035),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Material(
          color: theme.colorScheme.surface,
          borderRadius: BorderRadius.circular(18),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(18),
            child: Container(
              padding: const EdgeInsets.all(13),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: theme.colorScheme.outline),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: .11),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: CategoryIcon(
                      category: category,
                      size: 22,
                      fallbackIcon: icon,
                      color: color,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: infraHeading(
                            color:
                                Theme.of(context).brightness == Brightness.dark
                                ? infraDarkText
                                : ink,
                            fontSize: 13,
                            weight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Row(
                          children: [
                            StatusPill(label: status ?? body, color: color),
                            if (location != null) ...[
                              const SizedBox(width: 7),
                              Icon(
                                Icons.location_on_outlined,
                                color: muted,
                                size: 13,
                              ),
                              const SizedBox(width: 3),
                              Expanded(
                                child: Text(
                                  location!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(color: muted, fontSize: 10),
                                ),
                              ),
                            ],
                          ],
                        ),
                        if (date.isNotEmpty) ...[
                          const SizedBox(height: 7),
                          Row(
                            children: [
                              Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: muted,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                date,
                                style: TextStyle(color: muted, fontSize: 9.5),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PublicAdvisoryCard extends StatefulWidget {
  const _PublicAdvisoryCard({
    super.key,
    required this.advisory,
    required this.onTap,
    required this.showSeparator,
  });

  final Map<String, dynamic> advisory;
  final VoidCallback onTap;
  final bool showSeparator;

  @override
  State<_PublicAdvisoryCard> createState() => _PublicAdvisoryCardState();
}

class _PublicAdvisoryCardState extends State<_PublicAdvisoryCard> {
  late bool _liked;
  late int _reactionCount;
  bool _reacting = false;
  String? _reactionError;

  @override
  void initState() {
    super.initState();
    _liked =
        widget.advisory['user_has_reacted'] == true ||
        widget.advisory['user_has_reacted'] == 1;
    _reactionCount = int.tryParse('${widget.advisory['reaction_count']}') ?? 0;
  }

  Future<void> _toggleReaction() async {
    if (_reacting) return;
    if (!ApiService.isSignedIn) {
      showInfraNotice(
        context,
        'Sign in to react to city advisories.',
        kind: InfraNoticeKind.warning,
      );
      return;
    }
    setState(() {
      _reacting = true;
      _reactionError = null;
    });
    try {
      final result = await ApiService.toggleAdvisoryReaction(
        '${widget.advisory['id']}',
      );
      if (!mounted) return;
      setState(() {
        _liked = result.liked;
        _reactionCount = result.reactionCount;
      });
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _reactionError = error.toString().replaceFirst('Exception: ', ''),
      );
      showInfraNotice(context, _reactionError!, kind: InfraNoticeKind.error);
    } finally {
      if (mounted) setState(() => _reacting = false);
    }
  }

  Future<void> _openComments() => showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    barrierColor: Colors.black54,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
    ),
    clipBehavior: Clip.antiAlias,
    builder: (context) => AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: DraggableScrollableSheet(
        initialChildSize: .76,
        minChildSize: .48,
        maxChildSize: .94,
        expand: false,
        builder: (context, scrollController) => AdvisoryDetailsPage(
          advisory: widget.advisory,
          commentsOnly: true,
          commentsScrollController: scrollController,
        ),
      ),
    ),
  );

  Widget _fullBleed(
    BuildContext context,
    Widget child, {
    required double height,
  }) {
    final width = MediaQuery.sizeOf(context).width;
    return SizedBox(
      height: height,
      child: OverflowBox(
        alignment: Alignment.center,
        minWidth: width,
        maxWidth: width,
        child: SizedBox(width: width, height: height, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final muted = infraMutedTextColor(context);
    final type = (widget.advisory['type'] as String? ?? 'gen').toLowerCase();
    final color = switch (type) {
      'alert' || 'advertisement' => dark ? brandOrange : clay,
      'maint' => dark ? theme.colorScheme.primary : teal,
      _ => dark ? theme.colorScheme.primary : navy,
    };
    final label = switch (type) {
      'alert' || 'advertisement' => 'ADVERTISEMENT',
      'maint' => 'MAINTENANCE',
      _ => 'CITY ANNOUNCEMENT',
    };
    final icon = switch (type) {
      'alert' || 'advertisement' => Icons.local_offer_outlined,
      'maint' => Icons.build_outlined,
      _ => Icons.campaign_outlined,
    };
    final mediaUrl = publicMediaUrl(widget.advisory['media_url'] as String?);
    final mediaKind = widget.advisory['media_kind'] as String?;
    final date = _newsDate(
      widget.advisory['published_at']?.toString() ??
          widget.advisory['created_at']?.toString(),
    );
    final audienceValue =
        widget.advisory['barangay'] as String? ??
        widget.advisory['audience'] as String? ??
        'Mati City-wide';
    final audience = audienceValue.toLowerCase() == 'all barangays'
        ? 'Mati City-wide'
        : audienceValue;
    return Card(
      color: theme.scaffoldBackgroundColor,
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 20),
      shape: const RoundedRectangleBorder(),
      surfaceTintColor: Colors.transparent,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: widget.onTap,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(2, 10, 2, 12),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 19,
                        backgroundColor: theme.colorScheme.primary.withValues(
                          alpha: .14,
                        ),
                        child: Icon(
                          Icons.account_balance_rounded,
                          color: theme.colorScheme.primary,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    'Mati City Government',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: infraHeading(
                                      color: theme.colorScheme.onSurface,
                                      fontSize: 12.5,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.verified_rounded,
                                  color: theme.colorScheme.primary,
                                  size: 15,
                                ),
                              ],
                            ),
                            Text(
                              'Official city update',
                              style: TextStyle(
                                color: muted,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                if (mediaUrl != null)
                  _fullBleed(
                    context,
                    _AdvisoryMedia(url: mediaUrl, kind: mediaKind),
                    height: _AdvisoryMedia.defaultHeight,
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(0, 3, 0, 0),
            child: Row(
              children: [
                _AdvisoryReactionButton(
                  liked: _liked,
                  count: _reactionCount,
                  busy: _reacting,
                  onPressed: _toggleReaction,
                ),
                const SizedBox(width: 4),
                TextButton.icon(
                  onPressed: _openComments,
                  icon: const Icon(LucideIcons.messageCircle, size: 19),
                  label: Text(AppLocalizations.of(context).comment),
                  style: TextButton.styleFrom(
                    foregroundColor: muted,
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(2, 0, 2, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(icon, color: color, size: 13),
                          const SizedBox(width: 5),
                          Text(
                            label,
                            style: TextStyle(
                              color: color,
                              fontSize: 8.5,
                              letterSpacing: .55,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 9),
                Text(
                  widget.advisory['title'] as String? ?? 'City advisory',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: infraHeading(
                    color: theme.colorScheme.onSurface,
                    fontSize: 15,
                    weight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  widget.advisory['message'] as String? ?? '',
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(color: muted, fontSize: 11.5, height: 1.5),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: teal,
                      size: 14,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        audience,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: muted,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    if (date.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      Icon(Icons.schedule_rounded, color: muted, size: 12),
                      const SizedBox(width: 4),
                      Text(date, style: TextStyle(color: muted, fontSize: 9)),
                    ],
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: widget.onTap,
                    style: TextButton.styleFrom(
                      alignment: Alignment.centerLeft,
                      foregroundColor: theme.colorScheme.primary,
                      minimumSize: const Size(0, 34),
                      padding: EdgeInsets.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: Text(AppLocalizations.of(context).readMore),
                  ),
                ),
              ],
            ),
          ),
          if (widget.showSeparator)
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: _fullBleed(
                context,
                Divider(height: 1, thickness: 1, color: theme.dividerColor),
                height: 1,
              ),
            ),
        ],
      ),
    );
  }
}

class _AdvisoryReactionButton extends StatelessWidget {
  const _AdvisoryReactionButton({
    required this.liked,
    required this.count,
    required this.busy,
    required this.onPressed,
  });

  final bool liked;
  final int count;
  final bool busy;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: liked ? 'Unlike advisory' : 'Like advisory',
    child: TextButton.icon(
      onPressed: busy ? null : onPressed,
      icon: busy
          ? const SizedBox(
              width: 15,
              height: 15,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(
              liked ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              size: 18,
              color: liked ? clay : infraMutedTextColor(context),
            ),
      label: Text('$count'),
      style: TextButton.styleFrom(
        foregroundColor: liked ? clay : infraMutedTextColor(context),
        textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
      ),
    ),
  );
}

class AdvisoryDetailsPage extends StatefulWidget {
  const AdvisoryDetailsPage({
    super.key,
    required this.advisory,
    this.commentsOnly = false,
    this.commentsScrollController,
  });

  final Map<String, dynamic> advisory;
  final bool commentsOnly;
  final ScrollController? commentsScrollController;

  @override
  State<AdvisoryDetailsPage> createState() => _AdvisoryDetailsPageState();
}

class _AdvisoryDetailsPageState extends State<AdvisoryDetailsPage> {
  final _commentController = TextEditingController();
  final _commentFocusNode = FocusNode();
  final _commentsSectionKey = GlobalKey();
  late Map<String, dynamic> _advisory;
  List<Map<String, dynamic>> _comments = [];
  Map<String, dynamic>? _replyingTo;
  bool _loading = true;
  bool _sending = false;
  bool _reacting = false;
  late bool _liked;
  late int _reactionCount;
  String? _error;

  String get _advisoryId => '${widget.advisory['id']}';

  @override
  void initState() {
    super.initState();
    _advisory = widget.advisory;
    _liked =
        widget.advisory['user_has_reacted'] == true ||
        widget.advisory['user_has_reacted'] == 1;
    _reactionCount = int.tryParse('${widget.advisory['reaction_count']}') ?? 0;
    _loadSocial();
  }

  @override
  void dispose() {
    _commentController.dispose();
    _commentFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadSocial() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ApiService.advisorySocial(_advisoryId);
      if (!mounted) return;
      setState(() {
        _advisory = result['advisory'] as Map<String, dynamic>;
        _comments = result['comments'] as List<Map<String, dynamic>>;
        _reactionCount = int.tryParse('${result['reaction_count']}') ?? 0;
        _liked =
            result['user_has_reacted'] == true ||
            result['user_has_reacted'] == 1;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _toggleReaction() async {
    if (_reacting) return;
    if (!ApiService.isSignedIn) {
      showInfraNotice(
        context,
        'Sign in to react to city advisories.',
        kind: InfraNoticeKind.warning,
      );
      return;
    }
    setState(() => _reacting = true);
    try {
      final result = await ApiService.toggleAdvisoryReaction(_advisoryId);
      if (!mounted) return;
      setState(() {
        _liked = result.liked;
        _reactionCount = result.reactionCount;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _reacting = false);
    }
  }

  Future<void> _sendComment() async {
    final message = _commentController.text.trim();
    if (message.isEmpty || _sending) return;
    if (message.length > reportCommentMaxLength) {
      setState(
        () => _error =
            'Comments must be $reportCommentMaxLength characters or fewer.',
      );
      return;
    }
    if (!ApiService.isSignedIn) {
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const LoginPage()));
      if (mounted) setState(() {});
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    try {
      final comment = await ApiService.postAdvisoryComment(
        advisoryId: _advisoryId,
        message: message,
        replyToCommentId: _replyingTo == null
            ? null
            : int.tryParse('${_replyingTo!['id']}'),
      );
      if (!mounted) return;
      setState(() {
        _comments = [..._comments, comment];
        _commentController.clear();
        _replyingTo = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _error = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  void _replyToComment(Map<String, dynamic> comment) {
    final author = (comment['author_name']?.toString() ?? 'Resident')
        .trim()
        .replaceAll(RegExp(r'\s+'), ' ');
    final mention = '@${author.isEmpty ? 'Resident' : author} ';
    _commentController.value = TextEditingValue(
      text: mention,
      selection: TextSelection.collapsed(offset: mention.length),
    );
    setState(() {
      _replyingTo = comment;
      _error = null;
    });
    _commentFocusNode.requestFocus();
  }

  Future<void> _reportComment(Map<String, dynamic> comment) async {
    if (!ApiService.isSignedIn) {
      showInfraNotice(
        context,
        'Sign in to report a comment.',
        kind: InfraNoticeKind.warning,
      );
      return;
    }
    final commentId = int.tryParse('${comment['id']}');
    if (commentId == null) return;
    final reason = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(18, 4, 18, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Report comment',
                style: infraHeading(
                  color: Theme.of(context).colorScheme.onSurface,
                  fontSize: 20,
                  weight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Choose the reason that best fits. Your report is private.',
                style: TextStyle(
                  color: infraMutedTextColor(context),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 12),
              for (final reason in _advisoryCommentReportReasons)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.flag_outlined),
                  title: Text(reason['label']!),
                  onTap: () => Navigator.pop(context, reason['value']),
                ),
            ],
          ),
        ),
      ),
    );
    if (!mounted || reason == null) return;
    try {
      await ApiService.reportAdvisoryComment(
        advisoryId: _advisoryId,
        commentId: commentId,
        reason: reason,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Thanks for helping keep this community respectful.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(error.toString().replaceFirst('Exception: ', '')),
        ),
      );
    }
  }

  List<Widget> _buildCommentThreads() {
    final commentsById = {
      for (final comment in _comments)
        if (int.tryParse('${comment['id']}') case final int id) id: comment,
    };
    final repliesByParent = <int, List<Map<String, dynamic>>>{};
    final topLevelComments = <Map<String, dynamic>>[];
    for (final comment in _comments) {
      final parentId = int.tryParse('${comment['parent_comment_id']}');
      if (parentId != null && commentsById.containsKey(parentId)) {
        final rootId = int.tryParse(
          '${commentsById[parentId]!['parent_comment_id']}',
        );
        final threadId = rootId ?? parentId;
        (repliesByParent[threadId] ??= []).add(comment);
      } else {
        topLevelComments.add(comment);
      }
    }

    return [
      for (final comment in topLevelComments)
        Builder(
          builder: (context) {
            final commentId = int.tryParse('${comment['id']}');
            final replies = commentId == null
                ? const <Map<String, dynamic>>[]
                : repliesByParent[commentId] ?? const <Map<String, dynamic>>[];
            return Column(
              children: [
                _AdvisoryCommentCard(
                  comment: comment,
                  onReply: () => _replyToComment(comment),
                  onReport: () => _reportComment(comment),
                ),
                for (final reply in replies)
                  _AdvisoryCommentCard(
                    comment: reply,
                    replyToName: comment['author_name']?.toString(),
                    isReply: true,
                    onReply: () => _replyToComment(reply),
                    onReport: () => _reportComment(reply),
                  ),
              ],
            );
          },
        ),
    ];
  }

  Widget _buildCommentsSheet(ThemeData theme, Color muted) {
    final comments = _loading && _comments.isEmpty
        ? [
            const Padding(
              padding: EdgeInsets.all(28),
              child: Center(child: CircularProgressIndicator()),
            ),
          ]
        : _error != null && _comments.isEmpty
        ? [_AdvisoryInlineError(message: _error!, onRetry: _loadSocial)]
        : _comments.isEmpty
        ? [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 18),
              child: Column(
                children: [
                  Icon(Icons.forum_outlined, size: 30, color: muted),
                  const SizedBox(height: 10),
                  Text(
                    'Start the conversation',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Share a helpful comment about this city update.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: muted, fontSize: 12, height: 1.4),
                  ),
                ],
              ),
            ),
          ]
        : _buildCommentThreads();

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 38,
              height: 4,
              decoration: BoxDecoration(
                color: muted.withValues(alpha: .55),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Text(
                'Comments',
                style: infraHeading(
                  color: theme.colorScheme.onSurface,
                  fontSize: 17,
                  weight: FontWeight.w700,
                ),
              ),
            ),
            Divider(height: 1, color: theme.dividerColor),
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadSocial,
                child: ListView(
                  controller: widget.commentsScrollController,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                  children: comments,
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: _buildCommentComposer(theme, muted),
      ),
    );
  }

  Widget _buildCommentComposer(ThemeData theme, Color muted) => Container(
    padding: const EdgeInsets.fromLTRB(14, 8, 14, 10),
    decoration: BoxDecoration(
      color: theme.colorScheme.surface,
      border: Border(top: BorderSide(color: theme.dividerColor)),
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_replyingTo != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 10),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Replying to ${_replyingTo!['author_name'] ?? 'Resident'}',
                    style: TextStyle(color: muted, fontSize: 11),
                  ),
                ),
                IconButton(
                  tooltip: AppLocalizations.of(context).cancelReply,
                  visualDensity: VisualDensity.compact,
                  onPressed: () {
                    setState(() => _replyingTo = null);
                    _commentController.clear();
                  },
                  icon: const Icon(Icons.close_rounded, size: 17),
                ),
              ],
            ),
          ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: TextField(
                controller: _commentController,
                focusNode: _commentFocusNode,
                enabled: !_sending,
                minLines: 1,
                maxLines: 4,
                maxLength: reportCommentMaxLength,
                decoration: InputDecoration(
                  hintText: ApiService.isSignedIn
                      ? 'Write a comment...'
                      : 'Sign in to comment',
                  counterText: '',
                  filled: true,
                  fillColor: theme.scaffoldBackgroundColor,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 11,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: theme.colorScheme.outline),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(color: theme.colorScheme.outline),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(20),
                    borderSide: BorderSide(
                      color: theme.colorScheme.primary,
                      width: 1.5,
                    ),
                  ),
                ),
                onSubmitted: (_) => _sendComment(),
              ),
            ),
            const SizedBox(width: 8),
            IconButton.filled(
              tooltip: ApiService.isSignedIn
                  ? (_replyingTo == null ? 'Send comment' : 'Send reply')
                  : 'Sign in',
              onPressed: _sending ? null : _sendComment,
              icon: _sending
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      ApiService.isSignedIn
                          ? Icons.send_rounded
                          : Icons.login_rounded,
                    ),
            ),
          ],
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = infraMutedTextColor(context);
    final mediaUrl = publicMediaUrl(_advisory['media_url'] as String?);
    final audienceValue =
        _advisory['barangay'] as String? ??
        _advisory['audience'] as String? ??
        'Mati City-wide';
    final audience = audienceValue.toLowerCase() == 'all barangays'
        ? 'Mati City-wide'
        : audienceValue;
    final publishedAt = _newsDate(
      _advisory['published_at']?.toString() ??
          _advisory['created_at']?.toString(),
    );
    if (widget.commentsOnly) return _buildCommentsSheet(theme, muted);

    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      appBar: AppBar(
        title: Text(AppLocalizations.of(context).cityAdvisory),
        titleTextStyle: infraHeading(
          color: theme.colorScheme.onSurface,
          fontSize: 17,
          weight: FontWeight.w700,
        ),
        backgroundColor: theme.scaffoldBackgroundColor,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: AppLocalizations.of(context).back,
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Divider(height: 1, color: theme.dividerColor),
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: _loadSocial,
                child: ListView(
                  padding: const EdgeInsets.only(bottom: 24),
                  children: [
                    if (mediaUrl != null)
                      _AdvisoryMedia(
                        url: mediaUrl,
                        kind: _advisory['media_kind'] as String?,
                        height: 230,
                      ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              CircleAvatar(
                                radius: 19,
                                backgroundColor: theme.colorScheme.primary
                                    .withValues(alpha: .12),
                                child: Icon(
                                  Icons.account_balance_rounded,
                                  size: 19,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Mati City',
                                      style: TextStyle(
                                        color: theme.colorScheme.onSurface,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Official city advisory',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: muted,
                                        fontSize: 10,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.verified_rounded,
                                color: theme.colorScheme.primary,
                                size: 19,
                              ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _AdvisoryTypeBadge(
                            type: _advisory['type']?.toString() ?? 'gen',
                          ),
                          const SizedBox(height: 12),
                          Text(
                            _advisory['title']?.toString() ?? 'City advisory',
                            style: infraHeading(
                              color: theme.colorScheme.onSurface,
                              fontSize: 25,
                              weight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _AdvisoryMetaPill(
                                icon: Icons.location_on_outlined,
                                label: audience,
                              ),
                              if (publishedAt.isNotEmpty)
                                _AdvisoryMetaPill(
                                  icon: Icons.schedule_rounded,
                                  label: publishedAt,
                                ),
                            ],
                          ),
                          const SizedBox(height: 18),
                          Text(
                            _advisory['message']?.toString() ?? '',
                            style: TextStyle(
                              color: theme.colorScheme.onSurface,
                              fontSize: 15,
                              height: 1.65,
                            ),
                          ),
                          const SizedBox(height: 18),
                          Divider(height: 1, color: theme.dividerColor),
                          Row(
                            children: [
                              Expanded(
                                child: _AdvisoryReactionButton(
                                  liked: _liked,
                                  count: _reactionCount,
                                  busy: _reacting,
                                  onPressed: _toggleReaction,
                                ),
                              ),
                              Expanded(
                                child: TextButton.icon(
                                  onPressed: () {
                                    final sectionContext =
                                        _commentsSectionKey.currentContext;
                                    if (sectionContext != null) {
                                      unawaited(
                                        Scrollable.ensureVisible(
                                          sectionContext,
                                          duration: const Duration(
                                            milliseconds: 300,
                                          ),
                                          curve: Curves.easeOutCubic,
                                        ),
                                      );
                                    }
                                  },
                                  icon: Icon(
                                    Icons.mode_comment_outlined,
                                    size: 18,
                                    color: muted,
                                  ),
                                  label: Text(
                                    '${_comments.length} ${_comments.length == 1 ? 'comment' : 'comments'}',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Divider(height: 1, color: theme.dividerColor),
                          const SizedBox(height: 18),
                          Row(
                            key: _commentsSectionKey,
                            children: [
                              Expanded(
                                child: Text(
                                  'Comments',
                                  style: infraHeading(
                                    color: theme.colorScheme.onSurface,
                                    fontSize: 17,
                                    weight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                tooltip: AppLocalizations.of(context)
                                    .refreshFollowUp,
                                onPressed: _loading ? null : _loadSocial,
                                visualDensity: VisualDensity.compact,
                                icon: const Icon(
                                  Icons.refresh_rounded,
                                  size: 20,
                                ),
                              ),
                            ],
                          ),
                          if (_loading && _comments.isEmpty)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(24),
                                child: CircularProgressIndicator(),
                              ),
                            )
                          else if (_error != null && _comments.isEmpty)
                            _AdvisoryInlineError(
                              message: _error!,
                              onRetry: _loadSocial,
                            )
                          else if (_comments.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 22,
                              ),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surface,
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: theme.colorScheme.outline,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.forum_outlined,
                                    size: 28,
                                    color: muted,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'Start the conversation',
                                    style: TextStyle(
                                      color: theme.colorScheme.onSurface,
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Share a helpful comment about this city update.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 12,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ..._buildCommentThreads(),
                          if (_error != null && _comments.isNotEmpty)
                            _AdvisoryInlineError(
                              message: _error!,
                              onRetry: _loadSocial,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            _buildCommentComposer(theme, muted),
          ],
        ),
      ),
    );
  }
}

class _AdvisoryTypeBadge extends StatelessWidget {
  const _AdvisoryTypeBadge({required this.type});

  final String type;

  @override
  Widget build(BuildContext context) {
    final normalized = type.toLowerCase();
    final color = switch (normalized) {
      'alert' || 'advertisement' => clay,
      'maint' => teal,
      _ => navy,
    };
    final label = switch (normalized) {
      'alert' || 'advertisement' => 'ADVERTISEMENT',
      'maint' => 'MAINTENANCE',
      _ => 'CITY ANNOUNCEMENT',
    };
    final icon = switch (normalized) {
      'alert' || 'advertisement' => Icons.local_offer_outlined,
      'maint' => Icons.build_outlined,
      _ => Icons.campaign_outlined,
    };
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 14),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 9,
                letterSpacing: .6,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdvisoryMetaPill extends StatelessWidget {
  const _AdvisoryMetaPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(maxWidth: 250),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.colorScheme.primary),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: infraMutedTextColor(context),
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvisoryCommentBody extends StatelessWidget {
  const _AdvisoryCommentBody({
    required this.body,
    required this.color,
    required this.mentionColor,
    this.replyToName,
  });

  final String body;
  final Color color;
  final Color mentionColor;
  final String? replyToName;

  @override
  Widget build(BuildContext context) {
    final mention = replyToName == null ? '' : '@$replyToName';
    final hasMention = mention.isNotEmpty && body.startsWith(mention);
    return Text.rich(
      TextSpan(
        style: TextStyle(color: color, fontSize: 12, height: 1.45),
        children: [
          if (hasMention)
            TextSpan(
              text: mention,
              style: TextStyle(
                color: mentionColor,
                fontWeight: FontWeight.w700,
              ),
            ),
          TextSpan(text: hasMention ? body.substring(mention.length) : body),
        ],
      ),
    );
  }
}

class _AdvisoryCommentCard extends StatelessWidget {
  const _AdvisoryCommentCard({
    required this.comment,
    required this.onReply,
    required this.onReport,
    this.replyToName,
    this.isReply = false,
  });

  final Map<String, dynamic> comment;
  final VoidCallback onReply;
  final VoidCallback onReport;
  final String? replyToName;
  final bool isReply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted = infraMutedTextColor(context);
    final author = comment['author_name']?.toString() ?? 'Resident';
    final initial = author.trim().isEmpty
        ? 'R'
        : author.trim().characters.first.toUpperCase();
    final isRemoved =
        comment['is_removed'] == true ||
        comment['is_removed'] == 1 ||
        comment['is_removed'] == '1';
    final isMine =
        comment['is_mine'] == true ||
        comment['is_mine'] == 1 ||
        comment['is_mine'] == '1';
    final commentBody = isRemoved
        ? Container(
            width: double.infinity,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(
                alpha: .55,
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.shield_outlined, size: 16, color: muted),
                const SizedBox(width: 7),
                Expanded(
                  child: Text(
                    comment['body']?.toString() ?? 'This comment was removed for violating community guidelines.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 11,
                      fontStyle: FontStyle.italic,
                      height: 1.4,
                    ),
                  ),
                ),
              ],
            ),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AdvisoryCommentBody(
                body: comment['body']?.toString() ?? '',
                replyToName: replyToName,
                color: theme.colorScheme.onSurface,
                mentionColor: theme.colorScheme.primary,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onReply,
                  icon: const Icon(Icons.reply_rounded, size: 15),
                  label: Text(AppLocalizations.of(context).reply),
                  style: TextButton.styleFrom(
                    foregroundColor: muted,
                    visualDensity: VisualDensity.compact,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    textStyle: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          );
    return Container(
      margin: EdgeInsets.only(left: isReply ? 24 : 0, bottom: 12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (isReply)
            Container(
              width: 16,
              height: 42,
              margin: const EdgeInsets.only(right: 7),
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(color: theme.colorScheme.outline, width: 2),
                ),
              ),
            ),
          CircleAvatar(
            radius: isReply ? 14 : 17,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: .12),
            child: Text(
              initial,
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: isReply ? 10 : 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          SizedBox(width: isReply ? 7 : 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: EdgeInsets.fromLTRB(
                    isReply ? 10 : 12,
                    9,
                    isReply ? 10 : 12,
                    5,
                  ),
                  decoration: BoxDecoration(
                    color: isReply
                        ? theme.colorScheme.surfaceContainerHighest.withValues(
                            alpha: .55,
                          )
                        : theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(isReply ? 15 : 16),
                    border: isReply
                        ? null
                        : Border.all(color: theme.colorScheme.outline),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              author,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: theme.colorScheme.onSurface,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (!isRemoved && !isMine)
                            PopupMenuButton<String>(
                              tooltip: 'Comment actions for $author',
                              iconSize: 18,
                              padding: EdgeInsets.zero,
                              constraints: const BoxConstraints(
                                minWidth: 40,
                                minHeight: 40,
                              ),
                              onSelected: (action) {
                                if (action == 'report') onReport();
                              },
                              itemBuilder: (context) => const [
                                PopupMenuItem(
                                  value: 'report',
                                  child: Text('Report comment'),
                                ),
                              ],
                              icon: Icon(
                                Icons.more_horiz_rounded,
                                color: muted,
                              ),
                            ),
                          Text(
                            _newsDate(comment['created_at']?.toString()),
                            style: TextStyle(color: muted, fontSize: 9),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      commentBody,
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AdvisoryInlineError extends StatelessWidget {
  const _AdvisoryInlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      children: [
        Expanded(
          child: Text(
            message,
            style: const TextStyle(color: clay, fontSize: 11),
          ),
        ),
        TextButton(
          onPressed: onRetry,
          child: Text(AppLocalizations.of(context).retry),
        ),
      ],
    ),
  );
}

class _AdvisoryMedia extends StatefulWidget {
  static const defaultHeight = 170.0;

  const _AdvisoryMedia({
    required this.url,
    required this.kind,
    this.height = defaultHeight,
  });

  final String url;
  final String? kind;
  final double height;
  final bool showControls = true;
  final BoxFit videoFit = BoxFit.contain;

  @override
  State<_AdvisoryMedia> createState() => _AdvisoryMediaState();
}

class _AdvisoryMediaState extends State<_AdvisoryMedia> {
  static const _mediaLoadTimeout = Duration(seconds: 25);

  VideoPlayerController? _controller;
  Timer? _loadTimeout;
  bool _mediaFailed = false;
  int _mediaAttempt = 0;

  @override
  void initState() {
    super.initState();
    if (isVideoAdvisoryMedia(widget.kind, widget.url)) {
      _initializeVideo();
    } else {
      _startLoadTimeout();
    }
  }

  @override
  void didUpdateWidget(covariant _AdvisoryMedia oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.url == widget.url && oldWidget.kind == widget.kind) return;
    _loadTimeout?.cancel();
    final previousController = _controller;
    _controller = null;
    if (previousController != null) {
      previousController.removeListener(_handleVideoValue);
      unawaited(previousController.dispose());
    }
    _mediaFailed = false;
    _mediaAttempt = 0;
    if (isVideoAdvisoryMedia(widget.kind, widget.url)) {
      _initializeVideo();
    } else {
      _startLoadTimeout();
    }
  }

  void _startLoadTimeout() {
    _loadTimeout?.cancel();
    _loadTimeout = Timer(_mediaLoadTimeout, () {
      if (mounted) setState(() => _mediaFailed = true);
    });
  }

  void _initializeVideo() {
    _mediaFailed = false;
    _startLoadTimeout();
    final controller = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    _controller = controller;
    controller.addListener(_handleVideoValue);
    controller
        .initialize()
        .then((_) {
          if (!mounted || controller != _controller) return;
          _loadTimeout?.cancel();
          setState(() {});
        })
        .catchError((Object _) {
          if (!mounted || controller != _controller) return;
          _loadTimeout?.cancel();
          setState(() => _mediaFailed = true);
        });
  }

  void _handleVideoValue() {
    final controller = _controller;
    if (controller == null ||
        !controller.value.hasError ||
        _mediaFailed ||
        !mounted) {
      return;
    }
    _loadTimeout?.cancel();
    setState(() => _mediaFailed = true);
  }

  void _retryMedia() {
    setState(() {
      _mediaAttempt++;
      _mediaFailed = false;
    });
    if (isVideoAdvisoryMedia(widget.kind, widget.url)) {
      final oldController = _controller;
      _controller = null;
      if (oldController != null) {
        oldController.removeListener(_handleVideoValue);
        unawaited(oldController.dispose());
      }
      _initializeVideo();
    } else {
      _startLoadTimeout();
    }
  }

  @override
  void dispose() {
    _loadTimeout?.cancel();
    final controller = _controller;
    if (controller != null) {
      controller.removeListener(_handleVideoValue);
      unawaited(controller.dispose());
    }
    super.dispose();
  }

  Widget _mediaError(BuildContext context) => SizedBox(
    height: widget.height,
    width: double.infinity,
    child: ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: widget.showControls
          ? Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.broken_image_outlined,
                  color: infraMutedTextColor(context),
                  size: 28,
                ),
                const SizedBox(height: 5),
                Text(
                  'Media could not be loaded',
                  style: TextStyle(
                    color: infraMutedTextColor(context),
                    fontSize: 11,
                  ),
                ),
                TextButton(
                  onPressed: _retryMedia,
                  child: Text(AppLocalizations.of(context).retry),
                ),
              ],
            )
          : Center(
              child: Icon(
                Icons.broken_image_outlined,
                color: infraMutedTextColor(context),
                size: 24,
              ),
            ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (_mediaFailed) return _mediaError(context);
    if (widget.kind == 'gif') {
      return SizedBox(
        height: widget.height,
        width: double.infinity,
        child: ClipRect(
          child: Image.network(
            widget.url,
            width: double.infinity,
            height: widget.height,
            fit: BoxFit.cover,
            alignment: Alignment.center,
            gaplessPlayback: true,
            key: ValueKey('${widget.url}-$_mediaAttempt'),
            frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
              if (wasSynchronouslyLoaded || frame != null) {
                _loadTimeout?.cancel();
                return child;
              }
              return SkeletonShimmer(
                child: SkeletonBlock(
                  height: widget.height,
                  width: double.infinity,
                  radius: 0,
                ),
              );
            },
            errorBuilder: (_, _, _) => _mediaError(context),
          ),
        ),
      );
    }
    if (!isVideoAdvisoryMedia(widget.kind, widget.url)) {
      return Image.network(
        widget.url,
        height: widget.height,
        width: double.infinity,
        fit: BoxFit.cover,
        key: ValueKey('${widget.url}-$_mediaAttempt'),
        frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
          if (wasSynchronouslyLoaded || frame != null) {
            _loadTimeout?.cancel();
            return child;
          }
          return SkeletonShimmer(
            child: SkeletonBlock(
              height: widget.height,
              width: double.infinity,
              radius: 0,
            ),
          );
        },
        errorBuilder: (_, _, _) => _mediaError(context),
      );
    }
    if (_controller == null ||
        !_controller!.value.isInitialized ||
        _controller!.value.hasError) {
      return SkeletonShimmer(
        child: SkeletonBlock(
          height: widget.height,
          width: double.infinity,
          radius: 0,
        ),
      );
    }
    final video = Stack(
      alignment: Alignment.center,
      children: [
        VideoPlayer(_controller!),
        if (widget.showControls)
          IconButton.filled(
            tooltip: _controller!.value.isPlaying
                ? 'Pause video'
                : 'Play video',
            onPressed: () {
              final controller = _controller!;
              unawaited(
                controller.value.isPlaying
                    ? controller.pause()
                    : controller.play(),
              );
              setState(() {});
            },
            icon: Icon(
              _controller!.value.isPlaying ? Icons.pause : Icons.play_arrow,
            ),
          ),
      ],
    );
    if (widget.videoFit == BoxFit.cover) {
      return SizedBox.expand(
        child: FittedBox(
          fit: widget.videoFit,
          child: SizedBox(
            width: _controller!.value.size.width,
            height: _controller!.value.size.height,
            child: video,
          ),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: _controller!.value.aspectRatio,
      child: video,
    );
  }
}

class _NewsFilterBar extends StatelessWidget {
  const _NewsFilterBar({
    required this.selectedCategory,
    required this.categories,
    required this.onCategorySelected,
    this.isAdvisory = false,
  });

  final String selectedCategory;
  final List<String> categories;
  final ValueChanged<String> onCategorySelected;
  final bool isAdvisory;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    physics: const AlwaysScrollableScrollPhysics(),
    child: Padding(
      padding: const EdgeInsets.only(right: 20),
      child: Row(
        children: [
          for (var index = 0; index < categories.length; index++) ...[
            if (index > 0) const SizedBox(width: 10),
            _NewsFilterChip(
              label: categories[index],
              icon: switch (categories[index]) {
                'Roads' => Icons.add_road_rounded,
                'Public Buildings' => Icons.apartment_rounded,
                'Streetlights' => Icons.lightbulb_outline_rounded,
                'Electric Poles' => Icons.electric_bolt_rounded,
                'Drainage' => Icons.water_damage_outlined,
                'Resolved' => Icons.task_alt_rounded,
                'Advertisement' => Icons.local_offer_outlined,
                'Maintenance' => Icons.build_outlined,
                'Announcements' => Icons.campaign_outlined,
                _ => Icons.apps_rounded,
              },
              category: categories[index],
              selected: selectedCategory == categories[index],
              onTap: () => onCategorySelected(categories[index]),
            ),
          ],
        ],
      ),
    ),
  );
}

class _NewsFilterChip extends StatelessWidget {
  const _NewsFilterChip({
    required this.label,
    this.icon,
    this.category,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData? icon;
  final String? category;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: ExcludeSemantics(
      child: Material(
        color: selected
            ? Theme.of(context).colorScheme.primary
            : (Theme.of(context).brightness == Brightness.dark
                  ? infraDarkControl
                  : Colors.white),
        borderRadius: BorderRadius.circular(22),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: selected
                    ? (infraAppearance.value.highContrast
                          ? Theme.of(context).colorScheme.onPrimary
                          : Theme.of(context).colorScheme.primary)
                    : (Theme.of(context).brightness == Brightness.dark
                          ? (infraAppearance.value.highContrast
                                ? Theme.of(context).colorScheme.outline
                                : infraDarkBorder)
                          : (infraAppearance.value.highContrast
                                ? Theme.of(context).colorScheme.outline
                                : line)),
                width: infraAppearance.value.highContrast ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (icon != null) ...[
                  CategoryIcon(
                    category: category,
                    color: selected
                        ? Theme.of(context).colorScheme.onPrimary
                        : infraMutedTextColor(context),
                    size: 15,
                    fallbackIcon: icon,
                  ),
                  const SizedBox(width: 5),
                ],
                Text(
                  label,
                  style: TextStyle(
                    color: selected
                        ? Theme.of(context).colorScheme.onPrimary
                        : infraMutedTextColor(context),
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

class _NewsHeroCarousel extends StatelessWidget {
  const _NewsHeroCarousel({
    required this.stories,
    required this.controller,
    required this.currentPage,
    required this.onPageChanged,
  });

  final List<({String image, String title, String subtitle, String date})>
  stories;
  final PageController controller;
  final int currentPage;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(18),
    child: SizedBox(
      height: 188,
      child: Stack(
        children: [
          PageView.builder(
            controller: controller,
            itemCount: stories.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, index) {
              final story = stories[index];
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    story.image,
                    fit: BoxFit.cover,
                    frameBuilder:
                        (context, child, frame, wasSynchronouslyLoaded) {
                          if (wasSynchronouslyLoaded || frame != null) {
                            return child;
                          }
                          return const SkeletonShimmer(
                            child: SkeletonBlock(
                              height: 188,
                              width: double.infinity,
                              radius: 0,
                            ),
                          );
                        },
                    errorBuilder: (_, _, _) => const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [deepNavy, teal],
                          begin: Alignment.bottomLeft,
                          end: Alignment.topRight,
                        ),
                      ),
                      child: Center(
                        child: Icon(
                          Icons.location_city_rounded,
                          color: Colors.white70,
                          size: 42,
                        ),
                      ),
                    ),
                  ),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [Colors.transparent, Color(0xD9092732)],
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 32),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'FEATURED CITY UPDATE',
                          style: TextStyle(
                            color: Color(0xFFB9E0E2),
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          story.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: infraHeading(
                            color: Colors.white,
                            fontSize: 18,
                            weight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            const Icon(
                              Icons.campaign_outlined,
                              color: Color(0xFF8BE0D4),
                              size: 14,
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                story.subtitle,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 10.5,
                                ),
                              ),
                            ),
                            if (story.date.isNotEmpty) ...[
                              const SizedBox(width: 9),
                              const Icon(
                                Icons.schedule_rounded,
                                color: Colors.white60,
                                size: 12,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                story.date,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 9,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
          Positioned(
            bottom: 9,
            right: 16,
            child: Row(
              children: [
                for (var index = 0; index < stories.length; index++)
                  Semantics(
                    button: true,
                    label: 'Show featured update ${index + 1}',
                    child: GestureDetector(
                      onTap: () => controller.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 350),
                        curve: Curves.easeOutCubic,
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(7),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: index == currentPage ? 18 : 6,
                          height: 6,
                          decoration: BoxDecoration(
                            color: index == currentPage
                                ? Colors.white
                                : Colors.white60,
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
