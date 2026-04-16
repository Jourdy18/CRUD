import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class HomePage extends StatefulWidget {
  @override
  _HomePageState createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final TextEditingController controller = TextEditingController();

  final CollectionReference items =
      FirebaseFirestore.instance.collection('items');


  void tambahData() async {
    if (controller.text.isEmpty) return;

    await items.add({
      'name': controller.text,
    });

    controller.clear();
  }

  void updateData(String id, String oldName) {
    controller.text = oldName;

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("Update Data"),
        content: TextField(controller: controller),
        actions: [
          TextButton(
            onPressed: () async {
              await items.doc(id).update({
                'name': controller.text,
              });
              controller.clear();
              Navigator.pop(context);
            },
            child: Text("Update"),
          )
        ],
      ),
    );
  }

  void deleteData(String id) async {
    await items.doc(id).delete();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("firebase CRUD")),
      body: Column(
        children: [
        
          Padding(
            padding: EdgeInsets.all(10),
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: "Masukkan nama",
                border: OutlineInputBorder(),
              ),
            ),
          ),
 

          ElevatedButton(
            onPressed: tambahData,
            child: Text("Tambah Data"),
          ),


          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: items.snapshots(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return Center(child: Text("Loading..."));
                }

                final data = snapshot.data!.docs;

                return ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final doc = data[index];

                    return ListTile(
                      title: Text(doc['name']),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          
                          IconButton(
                            icon: Icon(Icons.edit, color: Colors.orange),
                            onPressed: () =>
                                updateData(doc.id, doc['name']),
                          ),


                          IconButton(
                            icon: Icon(Icons.delete, color: Colors.red),
                            onPressed: () => deleteData(doc.id),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          )
        ],
      ),
    );
  }
}