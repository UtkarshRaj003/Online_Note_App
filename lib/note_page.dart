import 'package:flutter/material.dart';
import 'package:online_database/backend/databasefunction.dart';

class AddNote extends StatefulWidget {
  final String? existingTitle;
  final String? existingDescription;
  const AddNote({super.key, this.existingTitle, this.existingDescription});

  @override
  State<AddNote> createState() => _AddNoteState();
}

class _AddNoteState extends State<AddNote> {
  late TextEditingController titleController;
  late TextEditingController descriptionController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.existingTitle ?? '');
    descriptionController =
        TextEditingController(text: widget.existingDescription ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: Icon(Icons.check),
            tooltip: 'Save',
            onPressed: () async {
              if (widget.existingTitle != null) {
                // update
                await update('Notes', widget.existingTitle!, 'title',
                    titleController.text);
                await update('Notes', widget.existingTitle!, 'description',
                    descriptionController.text);
              } else {
                // create
                await create(titleController.text, descriptionController.text);
              }
              Navigator.pop(context, true);
            },
          ),
          IconButton(
            icon: Icon(Icons.close),
            tooltip: 'Cancel',
            onPressed: () => Navigator.pop(context),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: TextField(
                  keyboardType: TextInputType.emailAddress,
                  controller: titleController,
                  style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                  decoration: InputDecoration(
                      hintText: "Title",
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 28,
                        fontWeight: FontWeight.w500,
                      ),
                      border: InputBorder.none)),
            ),
            SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.only(left: 10.0),
              child: TextField(
                  keyboardType: TextInputType.emailAddress,
                  controller: descriptionController,
                  style: TextStyle(fontSize: 25),
                  decoration: InputDecoration(
                      hintText: "Description",
                      hintStyle: TextStyle(
                        color: Colors.grey,
                        fontSize: 25,
                        fontWeight: FontWeight.w400,
                      ),
                      border: InputBorder.none)),
            ),
          ],
        ),
      ),
    );
  }
}
