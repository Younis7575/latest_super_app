import 'package:flutter/material.dart';

class CustomMovieScreen extends StatelessWidget {
  final String imageUrl;
  final String movieName;
  final String description;
  final String duration;

  CustomMovieScreen({
    required this.imageUrl,
    required this.movieName,
    required this.description,
    required this.duration,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Movie Details'),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Section
            Container(
              height: 200, // Adjust the height as per your requirement
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(imageUrl),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            SizedBox(height: 20),

            // Movie Name
            Text(
              movieName,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 10),

            // Description
            Text(
              description,
              style: TextStyle(
                fontSize: 16,
              ),
            ),
            SizedBox(height: 20),

            // Like Button and Duration
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Like Button (You can replace the IconButton with any other like button widget)
                IconButton(
                  icon: Icon(Icons.favorite_border),
                  onPressed: () {
                    // Add your like functionality here
                  },
                ),
                // Duration
                Text(
                  'Duration: $duration',
                  style: TextStyle(
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

