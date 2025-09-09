import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:online_database/backend/databasefunction.dart';
import 'package:online_database/note_page.dart';
import 'package:intl/intl.dart';

class Home extends StatefulWidget {
  final VoidCallback toggleTheme;
  final bool isDarkMode;
  const Home({super.key, required this.toggleTheme, required this.isDarkMode});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  bool isSelectionMode = false;
  Set<int> selectedNotes = {};

  void toggleSelectionMode(bool enable) {
    setState(() {
      isSelectionMode = enable;
      if (!enable) selectedNotes.clear(); // Clear selection when disabled
    });
  }

  void toggleSelection(int index) {
    setState(() {
      if (selectedNotes.contains(index)) {
        selectedNotes.remove(index);
      } else {
        selectedNotes.add(index);
      }
    });
  }

  void togglePinSelectedNotes(List<QueryDocumentSnapshot> documents) async {
    for (int index in selectedNotes) {
      var note = documents[index];
      bool isPinned = (note['isPinned'] ?? 0) == 1;
      await togglePinStatus(note.id, !isPinned);
    }
    toggleSelectionMode(false);
  }

  void deleteSelectedNotes(List<QueryDocumentSnapshot> documents) async {
    for (int index in selectedNotes) {
      String docId = documents[index].id;
      await Delete('Notes', docId);
    }
    toggleSelectionMode(false);
  }

  @override
  Widget build(BuildContext context) {
    List<QueryDocumentSnapshot> documents = [];
    return Scaffold(
      appBar: AppBar(
        title: Text('All Notes'),
        actions: isSelectionMode
            ? [
                IconButton(
                  icon: Icon(Icons.delete),
                  onPressed: () => deleteSelectedNotes(documents),
                ),
                IconButton(
                  icon: Icon(Icons.push_pin),
                  onPressed: () => togglePinSelectedNotes(documents),
                ),
              ]
            : [
                IconButton(
                  icon: Icon(
                    widget.isDarkMode ? Icons.light_mode : Icons.dark_mode,
                  ),
                  onPressed: widget.toggleTheme, // Toggle theme on icon press
                  tooltip: widget.isDarkMode
                      ? "Switch to Light Mode"
                      : "Switch to Dark Mode",
                ),
                IconButton(
                  onPressed: () async {
                    await FirebaseAuth.instance.signOut();
                  },
                  icon: Icon(Icons.exit_to_app_sharp),
                )
              ],
      ),
      body: Container(
          child: StreamBuilder<QuerySnapshot>(
              stream:
                  FirebaseFirestore.instance.collection('Notes').snapshots(),
              builder: (context, databaseSnapshot) {
                if (databaseSnapshot.connectionState ==
                    ConnectionState.waiting) {
                  return Center(
                    child: CircularProgressIndicator(),
                  );
                } else if (databaseSnapshot.hasError) {
                  return Center(
                      child: Text('Error: ${databaseSnapshot.error}'));
                } else if (!databaseSnapshot.hasData ||
                    databaseSnapshot.data!.docs.isEmpty) {
                  return Center(child: Text('No data found.'));
                } else {
                  documents = databaseSnapshot.data!.docs;
                  print(documents);

                  // Sort pinned notes to appear first
                  documents.sort((a, b) {
                    int pinA = a['isPinned'] ?? 0;
                    int pinB = b['isPinned'] ?? 0;
                    return pinB.compareTo(pinA); // Descending order
                  });

                  return Padding(
                    padding: EdgeInsets.all(8),
                    child: GridView.builder(
                      itemCount: documents.length,
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2, // adjust according to design
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                        childAspectRatio: 1,
                      ),
                      itemBuilder: (context, index) {
                        var data =
                            documents[index].data() as Map<String, dynamic>;
                        final isSelected = selectedNotes.contains(index);
                        Timestamp? timestamp = data['createdAt'];
                        String timeText = timestamp != null
                            ? DateFormat('dd MMM yyyy, hh:mm a')
                                .format(timestamp.toDate())
                            : "No time";
                        return GestureDetector(
                            onLongPress: () => toggleSelectionMode(true),
                            onTap: () async {
                              if (isSelectionMode) {
                                toggleSelection(index);
                              } else {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => AddNote(
                                      existingTitle: data['title'],
                                      existingDescription: data['description'],
                                    ),
                                  ),
                                );
                              }
                            },
                            child: Container(
                              height: 500,
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? Colors.blue.withAlpha(100)
                                    : Colors.grey.withAlpha(100),
                                borderRadius: BorderRadius.circular(
                                    12), // Rounded corners
                                border: Border.all(
                                  width: 2,
                                  color: Colors.transparent,
                                ),
                              ),
                              child: Stack(children: [
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: Column(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              data['title'],
                                              style: TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 22),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            SizedBox(
                                              height: 10,
                                            ),
                                            Text(data['description'],
                                                style: TextStyle(
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 15),
                                                overflow: TextOverflow.ellipsis,
                                                maxLines: 2),
                                          ]),
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              'Created: $timeText',
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.orange.shade600),
                                            ),
                                          ),
                                          if (isSelectionMode)
                                            Icon(
                                              isSelected
                                                  ? Icons.check_circle
                                                  : Icons
                                                      .radio_button_unchecked,
                                              color: isSelected
                                                  ? Colors.blue
                                                  : Colors.grey,
                                            )
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
                                // 📌 Pin icon only when pinned
                                if ((data['isPinned'] ?? 0) == 1)
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: Icon(Icons.push_pin,
                                        color: Colors.orange),
                                  ),
                              ]),
                            ));
                      },
                    ),
                  );
                }
              })),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
              context, MaterialPageRoute(builder: (context) => AddNote()));
        },
        child: Icon(Icons.add),
      ),
    );
  }
}
