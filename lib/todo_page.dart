import 'package:carbide/carbide.dart';
import 'package:todo/async_state.dart';
import 'package:todo/todo.dart';
import 'package:todo/todo_page_cubit.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class TodoPage extends StatefulWidget {
  const TodoPage({super.key});

  @override
  State<TodoPage> createState() => _TodoPageState();
}

class _TodoPageState extends State<TodoPage> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTodo() {
    context.read<TodoPageCubit>().todoCubit.add(_controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    final theme = CarbonTheme.of(context);
    return ColoredBox(
      color: theme.background,
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: Padding(
              padding: const EdgeInsets.all(24).copyWith(bottom: 0),
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  Text(
                    'Todo list',
                    style: CarbonTypeStyles.heading04.copyWith(
                      color: theme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Row(
                    crossAxisAlignment: .end,
                    children: [
                      Expanded(
                        child: Focus(
                          onKeyEvent: _onKeyEvent,
                          child: CarbonTextInput(
                            // autofocus: true,
                            size: .lg,
                            controller: _controller,

                            labelText: 'New todo',
                            placeholder: 'What needs to be done?',
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      CarbonButton.iconOnly(
                        icon: CarbonIcons.add,
                        iconDescription: 'Add',
                        kind: .tertiary,
                        onPressed: _addTodo,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  Expanded(
                    child:
                        BlocBuilder<
                          TodoPageCubit,
                          AsyncState<TodoPageCubitState>
                        >(
                          builder: (context, asyncState) {
                            return switch (asyncState) {
                              AsyncLoading<TodoPageCubitState>() => const Align(
                                alignment: Alignment.topLeft,
                                child: Text('Loading...'),
                              ),
                              AsyncError<TodoPageCubitState>() => const Align(
                                alignment: Alignment.topLeft,
                                child: Text('Could not load todos.'),
                              ),
                              AsyncData<TodoPageCubitState>(
                                :TodoPageCubitState value,
                              ) =>
                                Column(
                                  crossAxisAlignment: .start,
                                  children: [
                                    RepaintBoundary(
                                      child: CarbonContentSwitcher(
                                        onChanged: (i) =>
                                            _select(TodoSelection.values[i]),
                                        switches: [
                                          for (var i in TodoSelection.values)
                                            CarbonSwitch(
                                              text: i.name.titleCase(),
                                            ),
                                        ],
                                      ),
                                    ),
                                    value.todos.isEmpty
                                        ? SizedBox(
                                            height: 48,
                                            child: Align(
                                              alignment: .centerLeft,

                                              child: Text(
                                                'No todos yet.',
                                                style: CarbonTypeStyles.body01
                                                    .copyWith(
                                                      color:
                                                          theme.textSecondary,
                                                    ),
                                              ),
                                            ),
                                          )
                                        : Expanded(
                                            child: ListView.builder(
                                              itemCount: value.todos.length,
                                              itemBuilder: (c, index) =>
                                                  itemBuilder(
                                                    c,
                                                    index,
                                                    value.todos,
                                                  ),
                                            ),
                                          ),
                                  ],
                                ),
                              //
                            };
                          },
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

  void _select(TodoSelection selection) {
    context.read<TodoPageCubit>().select(selection);
  }

  Widget itemBuilder(BuildContext context, int index, List<Todo> todos) {
    final todo = todos[index];
    return CarbonContainedListItem(
      icon: todo.isDone ? CarbonIcons.checkboxChecked : CarbonIcons.checkbox,
      action: CarbonIconButton(
        icon: CarbonIcons.trashCan,
        label: 'Remove',
        kind: CarbonButtonKind.ghost,
        onPressed: () async =>
            await context.read<TodoPageCubit>().todoCubit.remove(todo.id),
      ),
      onPressed: () async =>
          await context.read<TodoPageCubit>().todoCubit.toggle(todo.id),
      child: Text(todo.title),
    );
  }

  KeyEventResult _onKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent || event.logicalKey != .enter) {
      return KeyEventResult.ignored;
    }
    _addTodo();
    return .handled;
  }
}

extension on String {
  String titleCase() {
    return split(' ')
        .map(
          (word) => word.isEmpty
              ? word
              : '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}',
        )
        .join(' ');
  }
}
