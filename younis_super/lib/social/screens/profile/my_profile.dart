import 'package:fuodz/constants/ui_data/ui_color.dart';
import 'package:fuodz/social/helper/imports/common_import.dart';
import 'package:fuodz/social/screens/profile/update_profile.dart';
import 'package:fuodz/social/screens/profile/user_post_media.dart';
import 'package:fuodz/social/screens/settings_menu/settings.dart';
import '../../components/highlights_bar.dart';
import '../../components/sm_tab_bar.dart';
import '../../controllers/post/post_controller.dart';
import '../../controllers/story/highlights_controller.dart';
import '../../controllers/profile/profile_controller.dart';
import '../../model/post_search_query.dart';
import '../highlights/choose_stories.dart';
import '../highlights/hightlights_viewer.dart';
import '../reuseable_widgets/post_list.dart';
import '../settings_menu/settings_controller.dart';

class MyProfile extends StatefulWidget {
  final bool showBack;

  const MyProfile({Key? key, required this.showBack, required String type}) : super(key: key);

  @override
  MyProfileState createState() => MyProfileState();
}

class MyProfileState extends State<MyProfile>
    with SingleTickerProviderStateMixin {
  final ProfileController _profileController = Get.find( );
  final HighlightsController _highlightsController = HighlightsController();
  final SettingsController _settingsController = Get.find();

  final PostController _postController = Get.find();

  List<String> tabs = [postsString, mentionsString];

  TabController? controller;

  @override
  void initState() {
    super.initState();

    controller = TabController(vsync: this, length: tabs.length)
      ..addListener(() {});
    initialLoad();
  }

  initialLoad() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _profileController.clear();
      loadData();
    });
  }

  @override
  void didUpdateWidget(covariant MyProfile oldWidget) {
    super.didUpdateWidget(oldWidget);
    loadData();
  }

  @override
  void dispose() {
    _profileController.clear();
    _postController.clear();
    super.dispose();
  }

  loadData() {
    _profileController.getMyProfile();
    _profileController.getMentionPosts(AuthServices.currentUser!.id);
    PostSearchQuery query = PostSearchQuery();
    query.userId = AuthServices.currentUser!.id;
    _postController.setPostSearchQuery(query: query, callback: () {});
    _profileController.getReels(AuthServices.currentUser!.id);

    _highlightsController.getHighlights(userId: AuthServices.currentUser!.id);
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() => Scaffold(
          backgroundColor: AppColorConstants.backgroundColor,
          body: Stack(children: [
            if (_settingsController.appearanceChanged!.value) Container(),
            NestedScrollView(
                headerSliverBuilder:
                    (BuildContext context, bool innerBoxIsScrolled) {
                  return <Widget>[
                    SliverAppBar(
                      backgroundColor: PaintColor.PaintBlue,
                      pinned: true,
                      automaticallyImplyLeading: false,
                      expandedHeight: 540.0,
                      toolbarHeight: 0,
                      flexibleSpace: FlexibleSpaceBar(
                        background: Column(
                          children: [addProfileView(), addHighlightsView()],
                        ),
                      ),
                    ),
                    SliverPersistentHeader(
                      delegate: _SliverAppBarDelegate(
                        getTextTabBar(
                            tabs: tabs,
                            controller: controller,
                            canScroll: false),
                      ),
                      pinned: true,
                      // floating: true,
                    )
                  ];
                },
                body: TabBarView(
                  controller: controller,
                  children: [
                    PostList(
                      postSource: PostSource.posts,
                    ),
                    MentionsList(),
                  ],
                )),
          ]),
        ));
  }

  Widget addProfileView() {
    return Stack(
      children: [
        SizedBox(
          height: 480,
      ),
        Positioned(top: 0, left: 0, right: 0, child: appBar())
      ],
    );
  }

  addHighlightsView() {
    return GetBuilder<HighlightsController>(
        init: _highlightsController,
        builder: (ctx) {
          return _highlightsController.isLoading == true
              ? const StoryAndHighlightsShimmer()
              : HighlightsBar(
                  highlights: _highlightsController.highlights,
                  addHighlightCallback: () {
                    Get.to(() => const ChooseStoryForHighlights());
                  },
                  viewHighlightCallback: (highlight) {
                    Get.to(() => HighlightViewer(highlight: highlight))!
                        .then((value) {
                      loadData();
                    });
                  },
                );
        });
  }

  Widget appBar() {
    return Container(
      color: Colors.black26,
      height: 100,
      child: widget.showBack == true
          ? backNavigationBarWithIcon(
              title: '',
              icon: ThemeIcon.setting,
              iconColor: Colors.white,
              iconBtnClicked: () {
                Get.to(() => const Settings());
              }).tp(40)
          : titleNavigationBarWithIcon(
              title: '',
              icon: ThemeIcon.setting,
              iconColor: Colors.white,
              completion: () {
                Get.to(() => const Settings());
              }).tp(40),
    );
  }
}

class _SliverAppBarDelegate extends SliverPersistentHeaderDelegate {
  _SliverAppBarDelegate(this._tabBar);

  final TabBar _tabBar;

  @override
  double get minExtent => _tabBar.preferredSize.height;

  @override
  double get maxExtent => _tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context, double shrinkOffset, bool overlapsContent) {
    return Container(
      color: AppColorConstants.backgroundColor,
      child: _tabBar,
    );
  }

  @override
  bool shouldRebuild(_SliverAppBarDelegate oldDelegate) {
    return false;
  }
}
