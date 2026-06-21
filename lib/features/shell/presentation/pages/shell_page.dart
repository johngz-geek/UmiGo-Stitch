// lib/features/shell/presentation/pages/shell_page.dart
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../message/presentation/bloc/message_bloc.dart';
import '../../../message/presentation/bloc/message_state.dart';
import '../bloc/shell_bloc.dart';
import '../bloc/shell_event.dart';
import '../bloc/shell_state.dart';
import '../widgets/ug_bottom_nav_bar.dart';

class ShellPage extends StatelessWidget {
  final Widget child;
  const ShellPage({super.key, required this.child});

  static const List<String> _routes = ['/discover', '/moment', '/live', '/message', '/profile'];

  @override
  Widget build(BuildContext context) {
    return BlocListener<MessageBloc, MessageState>(
      listenWhen: (previous, current) => previous.totalUnreadCount != current.totalUnreadCount,
      listener: (context, messageState) {
        context.read<ShellBloc>().add(ShellEvent.unreadCountChanged(messageState.totalUnreadCount));
      },
      child: BlocBuilder<ShellBloc, ShellState>(
        builder: (context, state) {
          return Scaffold(
            body: child,
            bottomNavigationBar: UgBottomNavBar(
              currentIndex: state.currentIndex,
              unreadCount: state.unreadMessageCount,
              onTap: (index) {
                context.read<ShellBloc>().add(ShellEvent.tabChanged(index));
                context.go(_routes[index]);
            },
          ),
        );
      },
    ),
    );
  }
}
