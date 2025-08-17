import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';

import '../models/hospital_model.dart';
import '../providers/data_provider.dart';
import 'doctor_selection.dart';

const String DEFAULT_HOSPITAL_IMAGE_URL = 'https://i.ibb.co/89GMY26/hospital-placeholder.jpg';

class _FilterChipHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child; final double height;
  _FilterChipHeaderDelegate({required this.child, required this.height});
  @override Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) => Container(color: Theme.of(context).scaffoldBackgroundColor, child: child);
  @override double get maxExtent => height;
  @override double get minExtent => height;
  @override bool shouldRebuild(covariant _FilterChipHeaderDelegate oldDelegate) => oldDelegate.child != child || oldDelegate.height != height;
}

class HospitalListScreen extends StatefulWidget {
  final String selectedCity;
  const HospitalListScreen({super.key, required this.selectedCity});
  @override
  State<HospitalListScreen> createState() => _HospitalListScreenState();
}

class _HospitalListScreenState extends State<HospitalListScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<HospitalModel> _allHospitals = [];
  List<HospitalModel> _filteredHospitals = [];
  Set<String> _availableSpecialties = {};
  String? _selectedSpecialty;
  bool _isLoading = true;
  Object? _error;
  Timer? _debounce;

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
    _searchController.addListener(_onSearchChanged);
    _fetchHospitals();
  }

  @override
  void dispose() {
    _searchController.removeListener(_onSearchChanged);
    _searchController.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    _debounce = Timer(const Duration(milliseconds: 400), _applyFiltersAndSearch);
  }

  Future<void> _fetchHospitals() async {
    setState(() { _isLoading = true; _error = null; });
    try {
      final dataProvider = Provider.of<DataProvider>(context, listen: false);
      final hospitals = await dataProvider.fetchHospitalsByCity(widget.selectedCity);
      final specialties = hospitals.expand((h) => h.specialties).toSet();
      if (mounted) {
        setState(() {
          _allHospitals = hospitals;
          _filteredHospitals = hospitals;
          _availableSpecialties = specialties;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() { _isLoading = false; _error = e; });
    }
  }

  void _applyFiltersAndSearch() {
    List<HospitalModel> results = List.from(_allHospitals);
    if (_selectedSpecialty != null) {
      results = results.where((h) => h.specialties.contains(_selectedSpecialty)).toList();
    }
    final query = _searchController.text.toLowerCase().trim();
    if (query.isNotEmpty) {
      results = results.where((h) => h.name.toLowerCase().contains(query)).toList();
    }
    if (mounted) setState(() => _filteredHospitals = results);
  }

  void _onSpecialtyChipTapped(String specialty) {
    setState(() => _selectedSpecialty = (_selectedSpecialty == specialty) ? null : specialty);
    _applyFiltersAndSearch();
  }

  void _clearSpecialtyFilter() {
    setState(() => _selectedSpecialty = null);
    _applyFiltersAndSearch();
  }

  void _handleHospitalTap(BuildContext context, HospitalModel hospital) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => DoctorSelectionScreen(hospital: hospital)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _bgColor,
      body: RefreshIndicator(
        onRefresh: _fetchHospitals,
        color: _primaryColor,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            _buildSliverAppBar(),
            _buildStickyFilterChips(),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              sliver: _buildBodySliver(),
            ),
          ],
        ),
      ),
    );
  }

  SliverAppBar _buildSliverAppBar() {
    return SliverAppBar(
      systemOverlayStyle: SystemUiOverlayStyle.dark,
      backgroundColor: _appBarColor,
      elevation: 0,
      pinned: true,
      automaticallyImplyLeading: true,
      iconTheme: IconThemeData(color: _darkTextColor),
      expandedHeight: 160.0,
      flexibleSpace: Container(
        color: _appBarColor,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSearchBar(),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Text(
                'Hospitals in ${widget.selectedCity}',
                style: GoogleFonts.montserrat(
                  fontWeight: FontWeight.bold,
                  color: _darkTextColor,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  SliverPersistentHeader _buildStickyFilterChips() {
    return SliverPersistentHeader(
      pinned: true,
      delegate: _FilterChipHeaderDelegate(
        height: 60.0,
        child: Container(
          color: _bgColor,
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: _isLoading ? _buildFilterChipShimmer() : _buildFilterChips(),
        ),
      ),
    );
  }

  Widget _buildBodySliver() {
    if (_isLoading) return _buildLoadingShimmer();
    if (_error != null) return SliverFillRemaining(child: _buildErrorWidget(_error));
    if (_filteredHospitals.isEmpty) return SliverFillRemaining(child: _buildEmptyState());
    return SliverList(
      delegate: SliverChildBuilderDelegate((context, index) {
        return AnimationConfiguration.staggeredList(
          position: index,
          duration: const Duration(milliseconds: 400),
          child: SlideAnimation(
            verticalOffset: 50.0,
            child: FadeInAnimation(child: _buildHospitalCard(_filteredHospitals[index])),
          ),
        );
      }, childCount: _filteredHospitals.length),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.lato(color: _darkTextColor),
        decoration: InputDecoration(
          hintText: 'Search hospitals by name...',
          hintStyle: GoogleFonts.lato(color: _lightTextColor),
          prefixIcon: Icon(Icons.search, color: _darkTextColor.withOpacity(0.7)),
          filled: true,
          fillColor: _white,
          contentPadding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.grey.shade300)),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide(color: _primaryColor, width: 2)),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    if (_availableSpecialties.isEmpty) return const SizedBox.shrink();
    return ListView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      physics: const BouncingScrollPhysics(),
      children: [
        _buildChip('All', _selectedSpecialty == null, () => _clearSpecialtyFilter()),
        ..._availableSpecialties.map((s) => _buildChip(s, _selectedSpecialty == s, () => _onSpecialtyChipTapped(s))),
      ],
    );
  }

  Widget _buildChip(String label, bool isSelected, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: ActionChip(
        label: Text(label),
        onPressed: onTap,
        backgroundColor: isSelected ? _primaryColor : _white,
        labelStyle: GoogleFonts.lato(fontWeight: FontWeight.bold, color: isSelected ? _white : _darkTextColor),
        side: BorderSide(color: isSelected ? _primaryColor : Colors.grey.shade300),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      ),
    );
  }

  Widget _buildHospitalCard(HospitalModel hospital) {
    return Card(
      elevation: 4,
      shadowColor: _primaryColor.withOpacity(0.1),
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _handleHospitalTap(context, hospital),
        splashColor: _accentColor.withOpacity(0.1),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                Hero(tag: 'hospital__image_${hospital.id}', child: Image.network(hospital.imageUrl ?? DEFAULT_HOSPITAL_IMAGE_URL, height: 180, width: double.infinity, fit: BoxFit.cover, errorBuilder: (_, __, ___) => Image.network(DEFAULT_HOSPITAL_IMAGE_URL, height: 180, width: double.infinity, fit: BoxFit.cover))),
                Positioned.fill(child: Container(decoration: BoxDecoration(gradient: LinearGradient(colors: [Colors.black.withOpacity(0.6), Colors.transparent], begin: Alignment.bottomCenter, end: Alignment.topCenter, stops: const [0.0, 0.7])))),
                Positioned(bottom: 16, left: 16, right: 16, child: Text(hospital.name, style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: _white, shadows: [const Shadow(blurRadius: 10, color: Colors.black54)]))),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [Icon(Icons.location_on_outlined, color: _lightTextColor, size: 16), const SizedBox(width: 8), Expanded(child: Text(hospital.address, style: GoogleFonts.lato(fontSize: 13, color: _lightTextColor), overflow: TextOverflow.ellipsis))]),
                  const SizedBox(height: 12),
                  if (hospital.specialties.isNotEmpty) _buildSpecialtyRow(hospital.specialties),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${hospital.doctorCount} Specialist(s)', style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.w600, color: _accentColor)),
                      Row(
                        children: [
                          Text('View Doctors', style: GoogleFonts.lato(fontSize: 13, fontWeight: FontWeight.bold, color: _primaryColor)),
                          const SizedBox(width: 4),
                          Icon(Icons.arrow_forward_rounded, color: _primaryColor, size: 16),
                        ],
                      )
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpecialtyRow(List<String> specialties) {
    return SizedBox(
      height: 32,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: specialties.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(right: 8),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(color: _accentColor.withOpacity(0.15), borderRadius: BorderRadius.circular(8)),
            child: Text(specialties[index], style: GoogleFonts.lato(color: _primaryColor, fontWeight: FontWeight.w700, fontSize: 12)),
          );
        },
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
            (_, __) => const _ShimmerCard(),
        childCount: 5,
      ),
    );
  }

  Widget _buildFilterChipShimmer() => Shimmer.fromColors(baseColor: Colors.grey.shade300, highlightColor: Colors.grey.shade100, child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: List.generate(5, (_) => Padding(padding: const EdgeInsets.only(right: 8.0), child: Chip(label: Container(width: 60, height: 20, color: _white)) ))));
  Widget _buildErrorWidget(Object? error) => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.cloud_off_rounded, size: 80, color: Colors.grey), const SizedBox(height: 16), Text("An Error Occurred", style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: _darkTextColor)), const SizedBox(height: 8), const Text("Please check your connection and try again.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)), const SizedBox(height: 24), ElevatedButton.icon(onPressed: _fetchHospitals, icon: const Icon(Icons.refresh), label: const Text("Try Again"))]));
  Widget _buildEmptyState() => Center(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [const Icon(Icons.search_off, size: 80, color: Colors.grey), const SizedBox(height: 16), Text("No Hospitals Found", style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: _darkTextColor)), const SizedBox(height: 8), const Text("Try adjusting your search or filters.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey))]));
}

class _ShimmerCard extends StatelessWidget {
  const _ShimmerCard();
  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Card(
        elevation: 4,
        shadowColor: Colors.black.withOpacity(0.1),
        margin: const EdgeInsets.only(bottom: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(height: 180, color: Colors.white),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 14, width: 200, color: Colors.white),
                  const SizedBox(height: 16),
                  Container(height: 32, color: Colors.white),
                  const SizedBox(height: 16),
                  Container(height: 14, width: 150, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}