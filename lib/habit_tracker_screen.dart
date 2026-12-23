import 'package:flutter/material.dart'; // Flutter's ready-made widgets (Scaffold, AppBar, Text, ListView...)

class HabitTrackerScreen extends StatefulWidget { // the home screen; "Stateful" because the lists change when you swipe
  final String username; // the name sent from the Login or Register screen

  const HabitTrackerScreen({super.key, required this.username}); // constructor: a username must be given

  @override
  _HabitTrackerScreenState createState() => _HabitTrackerScreenState(); // creates the object that holds the changing data
}

class _HabitTrackerScreenState extends State<HabitTrackerScreen> {
  Map<String, String> selectedHabitsMap = {}; // habits still to do: habit name -> color
  Map<String, String> completedHabitsMap = {}; // habits already done: habit name -> color
  String name = ''; // the text shown in the app bar

  @override
  void initState() { // runs once when the screen opens
    super.initState(); // standard start
    // name = widget.username; // OPTIONAL: remove the // to show the username in the app bar (see the note below)
  }

  Future<void> _saveHabits() async { // will save habits later
    //save habits to preferences in the future
  }

  Color _getColorFromHex(String hexColor) { // turns text like "#ff5252" into a Flutter Color
    hexColor = hexColor.replaceAll('#', ''); // remove the # sign
    if (hexColor.length == 6) { // only red, green, blue were given
      hexColor = 'FF$hexColor'; // add "FF" in front = fully visible (opacity)
    }
    return Color(int.parse('0x$hexColor')); // text -> number -> Color
  }

  Color _getHabitColor(String habit, Map<String, String> habitsMap) { // finds the color of one habit
    String? colorHex = habitsMap[habit]; // look up the habit's color text (may be missing)
    if (colorHex != null) { // a color exists
      try { // converting can fail
        return _getColorFromHex(colorHex); // use the habit's color
      } catch (e) { // the text was not a valid color
        print('Error parsing color for $habit: $e'); // print the problem
      }
    }
    return Colors.blue; // default color when none exists or it was invalid
  }

  @override
  Widget build(BuildContext context) { // draws the screen
    return Scaffold( // basic page structure: app bar + body + button
      appBar: AppBar( // top bar
        backgroundColor: Colors.blue.shade700, // dark blue bar
        title: Text(
          name.isNotEmpty ? name : 'Loading...', // show the name if we have it, otherwise "Loading..."
          style: const TextStyle(
            fontSize: 24, // text size
            color: Colors.white, // white text
            fontWeight: FontWeight.bold, // bold
          ),
        ),
        automaticallyImplyLeading: true, // show a back arrow when there is a previous screen
      ),
      body: Column( // widgets stacked one under another
        children: [
          const Padding( // space around the heading
            padding: EdgeInsets.all(8.0), // 8 pixels on every side
            child: Text(
              'To Do 📝', // heading of the first list
              style: TextStyle(
                fontSize: 18, // size
                fontWeight: FontWeight.bold, // bold
              ),
            ),
          ),
          selectedHabitsMap.isEmpty // are there no habits to do?
              ? const Expanded( // YES: fill the free space with the empty message
                  child: Center( // centered
                    child: Text(
                      'Use the + button to create some habits!', // the empty-state message
                      style: TextStyle(fontSize: 18, color: Colors.grey), // grey text
                    ),
                  ),
                )
              : Expanded( // NO: show the list of habits
                  child: ListView.builder( // a scrolling list built item by item
                    padding: const EdgeInsets.all(16.0), // space around the list
                    itemCount: selectedHabitsMap.length, // how many habits
                    itemBuilder: (context, index) { // builds one row
                      String habit = selectedHabitsMap.keys.elementAt(index); // the habit name for this row
                      Color habitColor =
                          _getHabitColor(habit, selectedHabitsMap); // the habit's color
                      return Dismissible( // makes the row swipeable
                        key: Key(habit), // unique id for the row
                        direction: DismissDirection.endToStart, // swipe from right to left
                        onDismissed: (direction) { // runs after the swipe finishes
                          setState(() { // refresh the screen
                            String color = selectedHabitsMap.remove(habit)!; // take it out of "To Do"
                            completedHabitsMap[habit] = color; // put it into "Done"
                            _saveHabits(); // save (empty for now)
                          });
                        },
                        background: Container( // what shows behind the row while swiping
                          color: Colors.green, // green background
                          alignment: Alignment.centerRight, // content on the right
                          padding: const EdgeInsets.symmetric(horizontal: 20), // side space
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.end, // pushed to the right
                            children: [
                              Text(
                                'Swipe to Complete', // hint text
                                style: TextStyle(color: Colors.white), // white
                              ),
                              SizedBox(width: 10), // small gap
                              Icon(Icons.check, color: Colors.white), // check mark icon
                            ],
                          ),
                        ),
                        child: _buildHabitCard(habit, habitColor), // the visible habit card
                      );
                    },
                  ),
                ),
          const Divider(), // a thin line between the two lists
          const Padding( // space around the second heading
            padding: EdgeInsets.all(8.0),
            child: Text(
              'Done ✅🎉', // heading of the second list
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          completedHabitsMap.isEmpty // nothing completed yet?
              ? const Padding( // YES: show a hint
                  padding: EdgeInsets.all(16.0),
                  child: Text(
                    'Swipe right on an activity to mark as done.', // the empty-state message
                    style: TextStyle(fontSize: 16, color: Colors.grey), // grey text
                  ),
                )
              : Expanded( // NO: show the completed list
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16.0), // space around
                    itemCount: completedHabitsMap.length, // how many completed
                    itemBuilder: (context, index) { // builds one row
                      String habit = completedHabitsMap.keys.elementAt(index); // habit name
                      Color habitColor =
                          _getHabitColor(habit, completedHabitsMap); // its color
                      return Dismissible( // swipeable row
                        key: Key(habit), // unique id
                        direction: DismissDirection.startToEnd, // swipe from left to right
                        onDismissed: (direction) { // after the swipe
                          setState(() {
                            String color = completedHabitsMap.remove(habit)!; // take out of "Done"
                            selectedHabitsMap[habit] = color; // put back into "To Do" (undo)
                            _saveHabits(); // save (empty for now)
                          });
                        },
                        background: Container( // shown behind the row while swiping
                          color: Colors.red, // red background
                          alignment: Alignment.centerLeft, // content on the left
                          padding: const EdgeInsets.symmetric(horizontal: 20), // side space
                          child: const Row(
                            children: [
                              Icon(Icons.undo, color: Colors.white), // undo icon
                              SizedBox(width: 10), // gap
                              Text(
                                'Swipe to Undo', // hint text
                                style: TextStyle(color: Colors.white), // white
                              ),
                            ],
                          ),
                        ),
                        child: _buildHabitCard(habit, habitColor,
                            isCompleted: true), // card with a green check mark
                      );
                    },
                  ),
                ),
        ],
      ),
      floatingActionButton: selectedHabitsMap.isEmpty // only when there are no habits
          ? FloatingActionButton(
              onPressed: () {}, // does nothing yet (added in a later lab)
              backgroundColor: Colors.blue.shade700, // dark blue
              tooltip: 'Add Habits', // text shown on hover
              child: const Icon(Icons.add), // the + icon
            )
          : null, // no button otherwise
    );
  }

  Widget _buildHabitCard(String title, Color color,
      {bool isCompleted = false}) { // draws one habit card
    return Card( // a card with a shadow
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), // rounded corners
      color: color, // the habit's color
      child: Container(
        height: 60, // card height
        child: ListTile( // a row with a title and an optional icon
          title: Text(
            title.toUpperCase(), // habit name in capital letters
            style: const TextStyle(
              color: Colors.white, // white text
              fontWeight: FontWeight.bold, // bold
              fontSize: 16, // size
            ),
          ),
          trailing: isCompleted
              ? const Icon(Icons.check_circle, color: Colors.green, size: 28) // check mark for completed habits
              : null, // nothing for to-do habits
        ),
      ),
    );
  }
}