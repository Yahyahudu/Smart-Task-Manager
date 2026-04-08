import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class TaskLoadingShimmer extends StatelessWidget {
  const TaskLoadingShimmer({super.key});

  @override
  Widget build(BuildContext context) {
    return ListView.builder(
      itemCount: 5,
      itemBuilder: (_, __) => Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: const ListTile(
            leading: CircleAvatar(),
            title: SizedBox(height: 16, width: double.infinity),
            subtitle: SizedBox(height: 12, width: double.infinity),
            trailing: SizedBox(height: 12, width: 40),
          ),
        ),
      ),
    );
  }
}