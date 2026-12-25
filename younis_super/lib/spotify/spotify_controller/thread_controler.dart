


import 'package:fuodz/spotify/model/commentmodel.dart' as comment;
import 'package:fuodz/spotify/model/commentmodel.dart' as reply;
import 'package:fuodz/spotify/model/threadslistmodel.dart' as threads;
import '../../social/helper/imports/common_import.dart';
import '../../social/model/comment_model.dart';
import '../model/artistprofilemodel.dart';
import '../model/successmodel.dart';
import '../model/threadslistmodel.dart';
import '../webservice/apiservices.dart';

class ThreadController extends GetxController {
  // Observable variables
  var threadlistmodel = ThreadsListModel().obs;
  var uploadthreadsmodel = SuccessModel().obs;
  var addCommentModel = SuccessModel().obs;
  var likedislikeModel = SuccessModel().obs;
  var threadCommentListModel = CommentModel().obs;
  var replyCommentListModel = CommentModel().obs;
  var suggestartistProfileModel = ArtistProfileModel().obs;
  var artistProfileModel = ArtistProfileModel().obs;
  var addremovefollowModel = SuccessModel().obs;
  var deleteCommentModel = SuccessModel().obs;

  var loading = false.obs;
  var threaduploadLoading = false.obs;
  var cmtLoading = false.obs;
  var threadCommentLoading = false.obs;
  var replyLoading = false.obs;

  var threadslist = <threads.Result>[].obs;
  var commentlist = <comment.Result>[].obs;
  var threadid;
  var commentid;

  var threadTotalRows, threadtotalPage, threadcurrentPage;
  var threadisMorePage = false;

  var commentTotalRows, commenttotalPage, commentcurrentPage;
  var commentisMorePage = false;

  var replycommentTotalRows, replycommenttotalPage, replycommentcurrentPage;
  var replycommentisMorePage = false;
  var replycommentlist = <reply.Result>[].obs;

  var loadmore = false.obs;

  // Methods
  Future<void> getThreadsList(int pageNo) async {
    loading.value = true;
    threadlistmodel.value = await ApiService().threadssectionList(pageNo);

    debugPrint("threadlistmodel status :==> ${threadlistmodel.value.status}");
    debugPrint("threadlistmodel message :==> ${threadlistmodel.value.message}");

    if (threadlistmodel.value.status == 200) {
      setPodcastPaginationData(
        threadlistmodel.value.totalRows,
        threadlistmodel.value.totalPage,
        threadlistmodel.value.currentPage,
        threadlistmodel.value.morePage,
      );

      if (threadlistmodel.value.result != null && (threadlistmodel.value.result?.isNotEmpty ?? false)) {
        for (var i = 0; i < (threadlistmodel.value.result?.length ?? 0); i++) {
          threadslist.add(threadlistmodel.value.result![i]);
        }

        final Map<int, threads.Result> postMap = {};
        threadslist.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        threadslist.value = postMap.values.toList();

        setLoadMore(false);
      }
    }
    loading.value = false;
  }

  Future<void> getdeleteComment(int commentId) async {
    loading.value = true;
    deleteCommentModel.value = await ApiService().deletecomment(commentId);
    debugPrint("deleteCommentModel == ${deleteCommentModel.value.toJson()}");
    loading.value = false;
  }

  Future<void> getEditComment(int commentID, String comment) async {
    loading.value = true;
    // editmodel.value = await ApiService().editcomment(commentID, comment);
    // debugPrint("editcommentModel == ${editcommentModel.value.toJson()}");
    loading.value = false;
  }

  void setLoadMore(bool loadmoreValue) {
    loadmore.value = loadmoreValue;
  }

  void setCommentPaginationData(int? commentTotalRows, int? commenttotalPage,
      int? commentcurrentPage, bool? commentisMorePage) {
    this.commentcurrentPage = commentcurrentPage;
    this.commentTotalRows = commentTotalRows;
    this.commenttotalPage = commenttotalPage;
    this.commentisMorePage = commentisMorePage!;
  }

  void setreplyPaginationData(int? replycommentTotalRows, int? replycommenttotalPage,
      int? replycommentcurrentPage, bool? replycommentisMorePage) {
    this.replycommentcurrentPage = replycommentcurrentPage;
    this.replycommentTotalRows = replycommentTotalRows;
    this.replycommenttotalPage = replycommenttotalPage;
    this.replycommentisMorePage = replycommentisMorePage!;
  }

  void setPodcastPaginationData(int? threadTotalRows, int? threadtotalPage,
      int? threadcurrentPage, bool? threadisMorePage) {
    this.threadcurrentPage = threadcurrentPage;
    this.threadTotalRows = threadTotalRows;
    this.threadtotalPage = threadtotalPage;
    this.threadisMorePage = threadisMorePage!;
    debugPrint("podcastisMorePage.morePage ++ $threadisMorePage");
    debugPrint("threadTotalRows.morePage ++ $threadTotalRows");
    debugPrint("threadtotalPage.morePage ++ $threadtotalPage");
    debugPrint("threadcurrentPage.morePage ++ $threadcurrentPage");
  }

  void storeThreadID(dynamic isthreadID) {
    threadid = isthreadID;
  }

  void storeCommentId(dynamic iscoemmetnID) {
    commentid = iscoemmetnID;
  }

  Future<void> uploadNewThreads(String description, String image) async {
    threaduploadLoading.value = true;
    uploadthreadsmodel.value = await ApiService().uploadThreads(description, image);
    debugPrint("uploadthreadsmodel status :==> ${uploadthreadsmodel.value.status}");
    debugPrint("uploadthreadsmodel message :==> ${uploadthreadsmodel.value.message}");
    threaduploadLoading.value = false;
  }

  Future<void> getAddRemoveLike(int threadID) async {
    likedislikeModel.value = await ApiService().addRemoveLike(threadID);
    debugPrint("likedislikeModel status :==> ${likedislikeModel.value.status}");
    debugPrint("likedislikeModel message :==> ${likedislikeModel.value.message}");
  }

  void addremoveLike(int id, int position) {
    debugPrint("isFoloow before the click ==${threadslist[position].totalLike}");
    if (threadslist[position].isLike == 0) {
      threadslist[position].isLike = 1;
      threadslist[position].totalLike = (threadslist[position].totalLike ?? 0) + 1;
    } else {
      threadslist[position].isLike = 0;
      threadslist[position].totalLike = (threadslist[position].totalLike ?? 0) - 1;
    }
    update();
    getAddRemoveLike(id);
  }

  Future<void> getSuggestArtistList() async {
    loading.value = true;
    suggestartistProfileModel.value = await ApiService().getSugestedArtist();
    debugPrint("suggestartistProfileModel == ${suggestartistProfileModel.value.toJson()}");
    loading.value = false;
  }

  Future<void> getAddComment(int commentID, String comment, int threadID, int position) async {
    cmtLoading.value = true;
    addCommentModel.value = await ApiService().addComment(commentID, comment, threadID);
    debugPrint("addCommentModel status :==> ${addCommentModel.value.status}");
    debugPrint("addCommentModel message :==> ${addCommentModel.value.message}");

    threadlistmodel.value.result![position].totalComment = (threadlistmodel.value.result![position].totalComment ?? 0) + 1;
    getThreadComment(threadID, commentcurrentPage);
    cmtLoading.value = false;
  }

  Future<void> getThreadComment(int threadID, int pageNo) async {
    threadCommentLoading.value = true;
    threadCommentListModel.value = await ApiService().getComments(threadID, pageNo);
    debugPrint("threadCommentListModel status :==> ${threadCommentListModel.value.status}");
    debugPrint("threadCommentListModel message :==> ${threadCommentListModel.value.message}");

    if (threadCommentListModel.value.status == 200) {
      setCommentPaginationData(
          threadCommentListModel.value.totalRows,
          threadCommentListModel.value.totalPage,
          threadCommentListModel.value.currentPage,
          threadCommentListModel.value.morePage,
      );
      if (threadCommentListModel.value.result != null && (threadCommentListModel.value.result?.isNotEmpty ?? false)) {
        for (var i = 0; i < (threadCommentListModel.value.result?.length ?? 0); i++) {
          commentlist.add(threadCommentListModel.value.result![i]);
        }

        final Map<int, comment.Result> postMap = {};
        commentlist.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        commentlist.value = postMap.values.toList();
        setLoadMore(false);
      }
    }
    threadCommentLoading.value = false;
  }

  Future<void> getReplyComment(int commentID, int pageNo) async {
    replyLoading.value = true;
    replyCommentListModel.value = await ApiService().getReplyComments(commentID, pageNo);
    debugPrint("replyCommentListModel status :==> ${replyCommentListModel.value.status}");
    debugPrint("replyCommentListModel message :==> ${replyCommentListModel.value.message}");

    if (replyCommentListModel.value.status == 200) {
      setreplyPaginationData(
          replyCommentListModel.value.totalRows,
          replyCommentListModel.value.totalPage,
          replyCommentListModel.value.currentPage,
          replyCommentListModel.value.morePage,
      );
      if (replyCommentListModel.value.result != null && (replyCommentListModel.value.result?.isNotEmpty ?? false)) {
        for (var i = 0; i < (replyCommentListModel.value.result?.length ?? 0); i++) {
          replycommentlist.add(replyCommentListModel.value.result![i]);
        }

        final Map<int, reply.Result> postMap = {};
        replycommentlist.forEach((item) {
          postMap[item.id ?? 0] = item;
        });
        replycommentlist.value = postMap.values.toList();
        setLoadMore(false);
      }
    }
    replyLoading.value = false;
  }

  void setLoading(bool bool) {}

  addremovefollow(int? id) {}
}
