// lib/screens/doctor_selection.dart

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../models/hospital_model.dart';
import '../models/doctor_model.dart';
import '../providers/data_provider.dart';
import 'booking/booking_screen.dart';

const String DEFAULT_DOCTOR_IMAGE_URL = 'https://i.ibb.co/C9jK2nB/doctor-placeholder.jpg';
const String DEFAULT_HOSPITAL_IMAGE_URL = 'https://i.ibb.co/89GMY26/hospital-placeholder.jpg';


class DoctorSelectionScreen extends StatefulWidget {
  final HospitalModel hospital;
  const DoctorSelectionScreen({super.key, required this.hospital});
  @override
  State<DoctorSelectionScreen> createState() => _DoctorSelectionScreenState();
}

class _DoctorSelectionScreenState extends State<DoctorSelectionScreen> {
  late Future<List<DoctorModel>> _doctorsFuture;

  final Color _bgColor = const Color(0xFFF1F8E9);
  final Color _appBarColor = const Color(0xFFA5D6A7);
  final Color _primaryColor = const Color(0xFF1B5E20);
  final Color _accentColor = const Color(0xFF4CAF50);
  final Color _darkTextColor = const Color(0xFF1F2E2A);
  final Color _lightTextColor = Colors.black54;
  final Color _white = Colors.white;

  @override
  void initState() {
    super.initState();
    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    _doctorsFuture = dataProvider.fetchDoctorsForHospital(widget.hospital.id);
  }

  void _handleDoctorTap(DoctorModel doctor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          hospital: widget.hospital,
          doctor: doctor,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Text(
                'Available Doctors',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: _darkTextColor,
                ),
              ),
            ),
          ),
          FutureBuilder<List<DoctorModel>>(
            future: _doctorsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildLoadingShimmerSliver();
              }
              if (snapshot.hasError) {
                return SliverFillRemaining(child: _buildErrorWidget(snapshot.error));
              }
              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return SliverFillRemaining(child: _buildEmptyState());
              }

              final doctors = snapshot.data!;
              return SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) => AnimationConfiguration.staggeredList(
                      position: index,
                      duration: const Duration(milliseconds: 375),
                      child: SlideAnimation(
                        verticalOffset: 50.0,
                        child: FadeInAnimation(
                          child: _buildDoctorCard(doctors[index]),
                        ),
                      ),
                    ),
                    childCount: doctors.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 220.0,
      pinned: true,
      backgroundColor: _appBarColor,
      iconTheme: IconThemeData(color: _darkTextColor),
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: true,
        titlePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        title: Text(
          widget.hospital.name,
          style: GoogleFonts.montserrat(
            fontWeight: FontWeight.bold,
            color: _white,
            fontSize: 16,
            shadows: [const Shadow(blurRadius: 4, color: Colors.black54)],
          ),
          textAlign: TextAlign.center,
        ),
        background: Hero(
          tag: 'hospital__image_${widget.hospital.id}',
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.network(
                widget.hospital.imageUrl ?? DEFAULT_HOSPITAL_IMAGE_URL,
                fit: BoxFit.cover,
                errorBuilder: (_,__,___) => Image.network(DEFAULT_HOSPITAL_IMAGE_URL, fit: BoxFit.cover),
              ),
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black.withOpacity(0.7), Colors.transparent],
                    begin: Alignment.bottomCenter,
                    end: Alignment.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildDoctorCard(DoctorModel doctor) {
    return Card(
      elevation: 2,
      shadowColor: _primaryColor.withOpacity(0.08),
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 1),
      ),
      child: ListTile(
        onTap: () => _handleDoctorTap(doctor),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        leading: CircleAvatar(
          radius: 32,
          backgroundColor: _bgColor,
          backgroundImage: NetworkImage(doctor.imageUrl ?? DEFAULT_DOCTOR_IMAGE_URL),
          onBackgroundImageError: (_, __) {},
        ),
        title: Text(
            doctor.name,
            style: GoogleFonts.montserrat(fontSize: 16, fontWeight: FontWeight.bold, color: _darkTextColor)
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(doctor.specialty, style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.w600, color: _accentColor)),
            const SizedBox(height: 4),
            if (doctor.qualifications != null && doctor.qualifications!.isNotEmpty)
              Text(
                doctor.qualifications!,
                style: GoogleFonts.lato(fontSize: 12, color: _lightTextColor),
              ),
          ],
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (doctor.fee != null && doctor.fee! > 0)
              Text(
                  '₹${doctor.fee}',
                  style: GoogleFonts.lato(fontSize: 15, fontWeight: FontWeight.bold, color: _primaryColor)
              ),
            const SizedBox(height: 4),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                    'Book Now',
                    style: GoogleFonts.lato(fontSize: 12, color: _lightTextColor, fontWeight: FontWeight.bold)
                ),
                const SizedBox(width: 2),
                Icon(Icons.arrow_forward_ios_rounded, size: 12, color: _lightTextColor)
              ],
            ),
          ],
        ),
      ),
    );
  }

  // --- <<< CRITICAL FIX: This now returns a SliverList, which is safe in a CustomScrollView >>> ---
  Widget _buildLoadingShimmerSliver() {
    return SliverPadding(
      padding: const EdgeInsets.all(16.0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
              (_, __) => Shimmer.fromColors(
            baseColor: Colors.grey.shade300,
            highlightColor: Colors.grey.shade100,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: Row(
                children: [
                  const CircleAvatar(radius: 32),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(height: 18, width: 200, color: _white),
                        const SizedBox(height: 8),
                        Container(height: 14, width: 150, color: _white),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          childCount: 5, // Show 5 shimmer items
        ),
      ),
    );
  }

  Widget _buildErrorWidget(Object? error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Text(
          "Could not load doctors. Please try again later.",
          textAlign: TextAlign.center,
          style: GoogleFonts.lato(fontSize: 16, color: _lightTextColor),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.person_search_outlined, size: 80, color: _lightTextColor.withOpacity(0.5)),
            const SizedBox(height: 16),
            Text(
              "No Doctors Listed",
              style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: _darkTextColor),
            ),
            const SizedBox(height: 8),
            Text(
              "We don't have any doctors listed for this hospital yet. Please check back later.",
              textAlign: TextAlign.center,
              style: GoogleFonts.lato(fontSize: 14, color: _lightTextColor),
            ),
          ],
        ),
      ).animate().fadeIn(),
    );
  }
}