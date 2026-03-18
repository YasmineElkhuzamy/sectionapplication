import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List newsList = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchingData();
  }

  fetchingData() async {
    try {
      final response = await http.get(Uri.parse(
          "https://newsapi.org/v2/everything?q=tesla&from=2026-02-17&sortBy=publishedAt&apiKey=d36d24554f6e4d1eafb7d1e6d69f0ff5"));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          newsList = data["articles"];
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
        });
        print("Error: ${response.statusCode}");
      }
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      print("Exception: $e");
    }
  }
  Future<void> openLink(String url) async {
    final Uri uri = Uri.parse(url);

    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }
  Widget buildNewsItem(article) {
    return Card(
      elevation: 5,
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                article["urlToImage"] ?? "",
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,

                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 200,
                    width: double.infinity,
                    color: Colors.grey[300],
                    child: const Icon(
                      Icons.image_not_supported,
                      size: 50,
                      color: Colors.grey,
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            Text(
              article["title"] ?? "No Title",
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              article["author"] ?? "Unknown Author",
              style: const TextStyle(
                fontSize: 14,
                color: Colors.grey,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              article["description"] ?? "No Description",
              style: const TextStyle(fontSize: 15),
            ),

            const SizedBox(height: 8),

            Text(
              article["publishedAt"] ?? "",
              style: const TextStyle(
                fontSize: 12,
                color: Colors.black54,
              ),
            ),

            const SizedBox(height: 10),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  onPressed: () {
                    Share.share(
                      "${article["title"]}\n${article["url"]}",
                    );
                  },
                  icon: const Icon(Icons.share),
                ),
                IconButton(
                  onPressed: () {
                    openLink(article["url"]);
                  },
                  icon: const Icon(Icons.open_in_browser),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("News App"),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
        itemCount: newsList.length,
        itemBuilder: (context, index) {
          return buildNewsItem(newsList[index]);
        },
      ),
    );
  }
}


