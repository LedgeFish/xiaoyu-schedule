import 'package:material_ui/material_ui.dart';

import '../../../data/db/app_database.dart';
import '../../../design/widgets/note_body.dart';
import '../../../design/widgets/sticky_note.dart';

class EventCard extends StatelessWidget {
  const EventCard({
    super.key,
    required this.event,
    required this.now,
    required this.hasConflict,
    required this.onTap,
    required this.onComplete,
    this.highlighted = false,
    this.onLongPress,
  });

  final Event event;
  final DateTime now;
  final bool hasConflict;
  final bool highlighted;
  final VoidCallback onTap;
  final VoidCallback onComplete;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 10),
      child: GestureDetector(
        onLongPress: onLongPress,
        child: StickyNote(
          seed: event.id,
          child: NoteBody(
            event: event,
            done: false,
            hasConflict: hasConflict,
            now: now,
            highlighted: highlighted,
            onTap: onTap,
            onComplete: onComplete,
          ),
        ),
      ),
    );
  }
}
