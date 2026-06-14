import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:navigation/providers/user_places.dart';
import 'package:navigation/widgets/location_input.dart';

class AddPlaceScreen extends ConsumerStatefulWidget {
  const AddPlaceScreen({super.key});

  @override
  ConsumerState<AddPlaceScreen> createState() => _AddPlaceScreenState();
}

class _AddPlaceScreenState extends ConsumerState<AddPlaceScreen> {
  final _titleController = TextEditingController();

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  void savePlace() {
    final title = _titleController.text;
    if (title.isEmpty) {
      return;
    }

    ref.read(userPlacesProvider.notifier).addPlace(title);
    print('READ $title');
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add new Place')),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(15),
        child: Column(
          children: [
            TextField(
              decoration: InputDecoration(labelText: 'Title'),
              controller: _titleController,
              style: TextStyle(color: Color.fromARGB(255, 232, 225, 225)),
            ),
            SizedBox(height: 35),
            ElevatedButton.icon(
              onPressed: savePlace,
              label: const Text('Add Location'),
              icon: const Icon(Icons.add),
            ),
            SizedBox(height: 40),
            LocationInput(),
          ],
        ),
      ),
    );
  }
}
