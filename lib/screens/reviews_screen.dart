import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';

class ReviewsScreen extends StatelessWidget {
  const ReviewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final Color primaryColor = const Color(0xFF1B5E20);
    final Color bgColor = const Color(0xFFE9F5E9);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        title: Text('Reviews & Testimonials', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.all(16.0),
        children: [
          _buildReviewCard(
            name: 'Karthik S.',
            review: 'Booking an appointment was incredibly fast and easy. The app is very user-friendly. A huge time-saver!',
            rating: 5,
          ),
          _buildReviewCard(
            name: 'Priya M.',
            review: 'I love that I can book for my parents without them needing to handle the app. The "Book for Others" feature is a lifesaver.',
            rating: 5,
          ),
          _buildReviewCard(
            name: 'Anjali Varma',
            review: 'Great interface and a very smooth process from selecting a doctor to payment. Highly recommended.',
            rating: 4,
          ),
          _buildReviewCard(
            name: 'Rohan Desai',
            review: 'Found a specialist in my city within minutes. The app works perfectly.',
            rating: 5,
          ),
        ].animate(interval: 100.ms).fadeIn(duration: 400.ms).slideY(begin: 0.2),
      ),
    );
  }

  Widget _buildReviewCard({required String name, required String review, required int rating}) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(name, style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, fontSize: 16, color: const Color(0xFF1B5E20))),
                Row(
                  children: List.generate(5, (index) => Icon(
                    index < rating ? Icons.star_rounded : Icons.star_border_rounded,
                    color: Colors.amber,
                    size: 20,
                  )),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '"$review"',
              style: GoogleFonts.lato(fontSize: 14, fontStyle: FontStyle.italic, color: Colors.black87, height: 1.5),
            ),
          ],
        ),
      ),
    );
  }
}