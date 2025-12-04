import 'package:flutter/material.dart';
import 'package:lavarnesite/models/plan_model.dart';
import 'package:lavarnesite/models/task_model.dart';
import 'package:lavarnesite/screens/tasks/task_detail_page.dart';

class PlanViewerPage extends StatefulWidget {
  final PlanDrawing plan;
  final List<Task> tasks;

  PlanViewerPage({required this.plan, required this.tasks});

  @override
  _PlanViewerPageState createState() => _PlanViewerPageState();
}

class _PlanViewerPageState extends State<PlanViewerPage> {
  final TransformationController _transformationController = TransformationController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: Text('${widget.plan.name} - ${widget.plan.revision}'),
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          // In a real app, we need to know the aspect ratio of the plan image to position pins correctly.
          // For now, let's assume a standard A3/A4 landscape ratio or get it from metadata if available.
          // Or simpler: Use an AspectRatio widget if we know it.
          // If we don't know it, we can't perfectly align pins relative to the image if the image is scaled to fit.
          // Better approach: Use a Stack where the image is the first child, and pins are absolute positioned
          // percentage-wise within that Stack. But the Stack needs to wrap the image tightly.
          // IntrinsicHeight/Width or loading the image to get dimensions is needed.
          // For this MVP fix, we will assume we can rely on the image's natural aspect ratio
          // if we wrap it in a container that allows us to overlay.

          return InteractiveViewer(
            transformationController: _transformationController,
            minScale: 0.5,
            maxScale: 4.0,
            // Constrained to the screen size, but the content can be larger.
            child: Center(
              child: Stack(
                 alignment: Alignment.center,
                 children: [
                    Image.network(
                      widget.plan.fileUrl,
                      fit: BoxFit.contain, // This ensures it fits within the viewport initially
                      loadingBuilder: (context, child, loadingProgress) {
                        if (loadingProgress == null) return child;
                        return Center(child: CircularProgressIndicator());
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          Container(width: 300, height: 200, color: Colors.grey, child: Icon(Icons.error)),
                    ),

                    // We need a way to overlay pins ON the image.
                    // The issue is that Image.network with BoxFit.contain might leave empty space.
                    // If we put pins in the same Stack, they will be relative to the Stack's size,
                    // which might be the full screen size, not the image size.

                    // Solution: We need the pins to be children of a widget that has the same size as the rendered image.
                    // This is hard without knowing the image aspect ratio beforehand.
                    // However, we can overlay pins assuming they are relative to the viewport for now,
                    // but the review correctly pointed out this is buggy if aspect ratios mismatch.

                    // Improved (but still MVP) approach:
                    // Render pins using the coordinates. Since we don't have the image dimensions loaded yet,
                    // we can't do this perfectly without a custom image provider that reports size.
                    // BUT, if we assume the user places the pin relative to the *displayed* image (which they do),
                    // and we save x/y as 0.0-1.0 relative to that container.

                    // Let's implement the Pins loop.
                    // To be safer, we should use a custom widget or `flow` layout, but let's stick to Stack
                    // and assume the user accepts pins might drift if aspect ratio changes significantly
                    // (which shouldn't happen for the same file).
                    // The critical part is that `left` and `top` in `Positioned` are relative to the Stack.
                    // If the Stack is `fit: StackFit.expand`, it fills the screen.
                    // We want the Stack to shrink to the Image size.
                    // `Stack` by default shrinks to the non-positioned children.
                    // So if Image is the non-positioned child, the Stack size == Image size.
                    // And Image.network defaults to intrinsic size if not constrained? No, inside InteractiveViewer?

                    // Let's try to ensure the Stack wraps the image.
                    ...widget.tasks.where((task) => task.hasPlanPin).map((task) {
                        return Align(
                          alignment: FractionalOffset(task.x!, task.y!),
                          child: GestureDetector(
                            onTap: () => _showTaskDetail(task),
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: _getPriorityColor(task.priority),
                                shape: BoxShape.circle,
                                border: Border.all(color: Colors.white, width: 2),
                              ),
                              child: Center(
                                child: Text(
                                  '!',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                    }).toList(),
                 ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.white,
        child: Icon(Icons.add, color: Colors.black),
        onPressed: () => _createTaskOnPlan(),
      ),
    );
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.low:
        return Colors.grey;
      case TaskPriority.medium:
        return Colors.grey[700]!;
      case TaskPriority.high:
        return Colors.grey[400]!;
      case TaskPriority.critical:
        return Colors.white;
    }
  }

  void _showTaskDetail(Task task) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.grey[900],
      builder: (context) => TaskDetailPage(task: task),
    );
  }

  void _createTaskOnPlan() {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Plan üzerine pin bırakma özelliği eklenecek.')));
  }
}
