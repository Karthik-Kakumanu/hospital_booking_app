// lib/screens/my_details_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/auth_provider.dart';
import '../models/user_model.dart';

class MyDetailsScreen extends StatefulWidget {
  const MyDetailsScreen({super.key});

  @override
  State<MyDetailsScreen> createState() => _MyDetailsScreenState();
}

class _MyDetailsScreenState extends State<MyDetailsScreen> {
  bool _isUploading = false;

  Future<void> _pickAndUploadImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.gallery, imageQuality: 50);

    if (image == null) return;

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final messenger = ScaffoldMessenger.of(context);
    final oldUrl = authProvider.user?.photoUrl;

    setState(() => _isUploading = true);

    try {
      final newUrl = await authProvider.updateProfilePicture(image);

      if (oldUrl != null && oldUrl.isNotEmpty) {
        await CachedNetworkImage.evictFromCache(oldUrl);
      }
      await CachedNetworkImage.evictFromCache(newUrl);

      messenger.showSnackBar(
        const SnackBar(content: Text('Profile picture updated!'), backgroundColor: Colors.green),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('Upload failed: $e'), backgroundColor: Colors.red),
      );
    } finally {
      if (mounted) {
        setState(() => _isUploading = false);
      }
    }
  }

  String _calculateAge(DateTime? dob) {
    if (dob == null) return 'Not Set';
    final now = DateTime.now();
    int age = now.year - dob.year;
    if (now.month < dob.month || (now.month == dob.month && now.day < dob.day)) {
      age--;
    }
    return age.toString();
  }

  @override
  Widget build(BuildContext context) {
    final UserModel? user = context.watch<AuthProvider>().user;
    final Color primaryColor = const Color(0xFF1B5E20);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text('My Details')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final String? photoUrl = user.photoUrl;

    return Scaffold(
      backgroundColor: const Color(0xFFE9F5E9),
      appBar: AppBar(
        title: Text('My Details', style: GoogleFonts.montserrat(fontWeight: FontWeight.bold, color: primaryColor)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: primaryColor),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Center(
            child: Column(
              children: [
                Stack(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundColor: primaryColor.withOpacity(0.1),
                      child: _isUploading
                          ? CircularProgressIndicator(color: primaryColor)
                          : ClipOval(
                        child: (photoUrl != null && photoUrl.isNotEmpty)
                            ? CachedNetworkImage(
                          imageUrl: photoUrl,
                          fit: BoxFit.cover,
                          width: 100,
                          height: 100,
                          placeholder: (context, url) =>
                              CircularProgressIndicator(color: primaryColor.withOpacity(0.5)),
                          errorWidget: (context, url, error) => Icon(Icons.person, size: 40, color: primaryColor),
                        )
                            : Text(
                          user.name?.substring(0, 1).toUpperCase() ?? 'U',
                          style: GoogleFonts.montserrat(fontSize: 40, color: primaryColor, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: _isUploading ? null : _pickAndUploadImage,
                        child: CircleAvatar(
                          radius: 18,
                          backgroundColor: Colors.white,
                          child: Icon(Icons.edit, size: 20, color: primaryColor),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Text(user.name ?? 'Valued User', style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: const Color(0xFF1F2E2A))),
                const SizedBox(height: 4),
                Text(user.phone, style: GoogleFonts.lato(fontSize: 16, color: Colors.black54)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          const Divider(),
          const SizedBox(height: 16),
          _buildDetailCard(title: 'Address', value: user.address ?? 'Not Set', icon: Icons.home_rounded),
          const SizedBox(height: 16),
          _buildDetailCard(title: 'City', value: user.city ?? 'Not Set', icon: Icons.location_city_rounded),
          const SizedBox(height: 16),
          _buildDetailCard(title: 'Date of Birth', value: user.dob != null ? DateFormat('dd MMMM yyyy').format(user.dob!) : 'Not Set', icon: Icons.cake_rounded),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(child: _buildDetailCard(title: 'Age', value: _calculateAge(user.dob), icon: Icons.tag_faces_rounded)),
            const SizedBox(width: 16),
            Expanded(child: _buildDetailCard(title: 'Weight', value: user.weight != null ? '${user.weight} kg' : 'Not Set', icon: Icons.monitor_weight_rounded)),
          ]),
        ],
      ),
    );
  }

  Widget _buildDetailCard({required String title, required String value, required IconData icon}) {
    return Card(
      elevation: 2,
      shadowColor: const Color(0xFF1B5E20).withOpacity(0.1),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(children: [
          Icon(icon, color: const Color(0xFF4CAF50), size: 24),
          const SizedBox(width: 16),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: GoogleFonts.lato(color: Colors.black54, fontSize: 12)),
            const SizedBox(height: 4),
            Text(value, style: GoogleFonts.poppins(color: const Color(0xFF1F2E2A), fontSize: 16, fontWeight: FontWeight.w600), overflow: TextOverflow.ellipsis),
          ])),
        ]),
      ),
    );
  }
}