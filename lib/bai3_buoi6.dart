import 'package:flutter/material.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:another_telephony/telephony.dart';

class Bai3Home extends StatelessWidget {
  const Bai3Home({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Main App"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              "Welcome to the Main App!",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const SmsReaderPage(),
                  ),
                );
              },
              child: const Text("Go to SMS Reader App"),
            ),

            const SizedBox(height: 10),

            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ContactsReaderPage(),
                  ),
                );
              },
              child: const Text("Go to Contacts Reader App"),
            ),
          ],
        ),
      ),
    );
  }
}

//////////////////////////////////////////////////////
// SMS PAGE
//////////////////////////////////////////////////////

class SmsReaderPage extends StatefulWidget {
  const SmsReaderPage({super.key});

  @override
  State<SmsReaderPage> createState() => _SmsReaderPageState();
}

class _SmsReaderPageState extends State<SmsReaderPage> {
  final Telephony telephony = Telephony.instance;

  List<SmsMessage> messages = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadSms();
  }

  Future<void> loadSms() async {
    try {

      PermissionStatus status = await Permission.sms.request();

      print("SMS Permission: $status");

      if (status.isGranted) {

        List<SmsMessage> smsList =
            await telephony.getInboxSms(
          columns: [
            SmsColumn.ADDRESS,
            SmsColumn.BODY,
            SmsColumn.DATE,
          ],
          sortOrder: [
            OrderBy(SmsColumn.DATE, sort: Sort.DESC),
          ],
        );

        print("Total SMS: ${smsList.length}");

        setState(() {
          messages = smsList;
          loading = false;
        });

      } else {

        print("Không có quyền đọc SMS");

        setState(() {
          loading = false;
        });

      }

    } catch (e) {

      print("Lỗi SMS: $e");

      setState(() {
        loading = false;
      });

    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("SMS Reader"),
      ),
      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : messages.isEmpty
              ? const Center(
                  child: Text("Không có SMS"),
                )
              : ListView.builder(
                  itemCount: messages.length,
                  itemBuilder: (context, index) {

                    final sms = messages[index];

                    return ListTile(
                      leading: const Icon(Icons.sms),

                      title: Text(
                        sms.body ?? "No Content",
                        maxLines: 2,
                      ),

                      subtitle: Text(
                        "Từ: ${sms.address ?? "Unknown"}",
                      ),
                    );
                  },
                ),
    );
  }
}

//////////////////////////////////////////////////////
// CONTACTS PAGE
//////////////////////////////////////////////////////

class ContactsReaderPage extends StatefulWidget {
  const ContactsReaderPage({super.key});

  @override
  State<ContactsReaderPage> createState() =>
      _ContactsReaderPageState();
}

class _ContactsReaderPageState
    extends State<ContactsReaderPage> {

  List<Contact> contacts = [];

  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadContacts();
  }

  Future<void> loadContacts() async {

    try {

      bool permission =
          await FlutterContacts.requestPermission();

      print("Contacts Permission: $permission");

      if (permission) {

        List<Contact> contactList =
            await FlutterContacts.getContacts(
          withProperties: true,
        );

        print("Total Contacts: ${contactList.length}");

        for (var c in contactList) {
          print(c.displayName);
        }

        setState(() {
          contacts = contactList;
          loading = false;
        });

      } else {

        print("Không có quyền contacts");

        setState(() {
          loading = false;
        });

      }

    } catch (e) {

      print("Lỗi Contacts: $e");

      setState(() {
        loading = false;
      });

    }
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text("Contacts Reader"),
      ),

      body: loading
          ? const Center(
              child: CircularProgressIndicator(),
            )

          : contacts.isEmpty

              ? const Center(
                  child: Text("Không có Contacts"),
                )

              : ListView.builder(
                  itemCount: contacts.length,

                  itemBuilder: (context, index) {

                    final contact = contacts[index];

                    String phone = "Không có số";

                    if (contact.phones.isNotEmpty) {
                      phone =
                          contact.phones.first.number;
                    }

                    return ListTile(

                      leading:
                          const Icon(Icons.person),

                      title: Text(
                        contact.displayName,
                      ),

                      subtitle: Text(phone),
                    );
                  },
                ),
    );
  }
}