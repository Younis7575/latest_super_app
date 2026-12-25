import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:fuodz/E-School/app/routes.dart';
import 'package:fuodz/E-School/data/models/topic.dart';
import 'package:fuodz/E-School/ui/widgets/noDataContainer.dart';
import 'package:fuodz/E-School/utils/animationConfiguration.dart';
import 'package:fuodz/E-School/utils/labelKeys.dart';
import 'package:fuodz/E-School/utils/uiUtils.dart';

// GetX Controller to manage the state
class TopicsController extends GetxController {
  // List of topics, wrapped in an observable
  var topics = <Topic>[].obs;
  int? childId;

  // Constructor to pass the topics and childId
  TopicsController({required List<Topic> initialTopics, this.childId}) {
    topics.value = initialTopics;
  }
}

class TopicsContainer extends StatelessWidget {
  // Initializing the controller using Get.put (Dependency Injection)
  final TopicsController controller = Get.put(
    TopicsController(
      initialTopics: [], // Pass your initial list here or dynamically
    ),
  );

  TopicsContainer({Key? key, required List<Topic> topics, int? childId})
      : super(key: key) {
    controller.childId = childId;
    controller.topics.value = topics; // Update the controller with passed topics
  }

  Widget _buildTopicDetailsContainer({
    required Topic topic,
    required BuildContext context,
  }) {
    return Animate(
      effects: customItemFadeAppearanceEffects(),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: InkWell(
          borderRadius: BorderRadius.circular(10.0),
          onTap: () {
            // Using Get.toNamed for navigation
            Navigator.of(context).pushNamed(
              Routes.topicDetails,
              arguments: {"topic": topic, "childId": controller.childId},
            );
          },
          child: Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15.0),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.background,
              borderRadius: BorderRadius.circular(10.0),
            ),
            width: MediaQuery.of(context).size.width * (0.85),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  UiUtils.getTranslatedLabel(context, topicNameKey),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onBackground,
                    fontWeight: FontWeight.w400,
                    fontSize: 12.0,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(
                  height: 2.5,
                ),
                Text(
                  topic.name,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.0,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(
                  height: 15,
                ),
                Text(
                  UiUtils.getTranslatedLabel(context, topicDescriptionKey),
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onBackground,
                    fontWeight: FontWeight.w400,
                    fontSize: 12.0,
                  ),
                  textAlign: TextAlign.start,
                ),
                const SizedBox(
                  height: 2.5,
                ),
                Text(
                  topic.description,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.secondary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14.0,
                  ),
                  textAlign: TextAlign.start,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Column(
        children: controller.topics.isEmpty
            ? [
                const NoDataContainer(
                  titleKey: noTopicsKey,
                )
              ]
            : controller.topics
                .map(
                  (topic) => _buildTopicDetailsContainer(
                      topic: topic, context: context),
                )
                .toList(),
      );
    });
  }
}
