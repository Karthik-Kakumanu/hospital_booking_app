// lib/screens/city_selection_screen.dart

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../models/city_model.dart';
import '../providers/auth_provider.dart';
import '../providers/data_provider.dart';
import 'home_screen.dart';

class CitySelectionScreen extends StatefulWidget {
  const CitySelectionScreen({super.key});

  @override
  State<CitySelectionScreen> createState() => _CitySelectionScreenState();
}

class _CitySelectionScreenState extends State<CitySelectionScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<CityModel> _allCities = [];
  List<CityModel> _filteredCities = [];
  late Future<List<CityModel>> _citiesFuture;

  bool _isLocating = false;

  final Color _solidGreenBg = const Color(0xFFC8E6C9);
  final Color _darkestGreenText = const Color(0xFF1B5E20);
  final Color _white = Colors.white;
  final Color _paleGreenBg = const Color(0xFFE8F5E9);

  @override
  void initState() {
    super.initState();
    _searchController.addListener(_filterCities);

    final dataProvider = Provider.of<DataProvider>(context, listen: false);
    _citiesFuture = dataProvider.fetchCities().then((cities) {
      if (mounted) {
        setState(() {
          _allCities = cities;
          _filteredCities = cities;
        });
      }
      return cities;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterCities() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredCities = _allCities.where((city) => city.name.toLowerCase().contains(query)).toList();
    });
  }

  Future<void> _selectCityAndProceed(String cityName) async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.setSelectedCity(cityName);
    if (mounted) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    }
  }

  Future<void> _getCurrentLocation() async {
    setState(() => _isLocating = true);
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) throw 'Location services are disabled.';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) throw 'Location permissions are denied';
      }
      if (permission == LocationPermission.deniedForever) throw 'Location permissions are permanently denied.';

      Position position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      List<Placemark> placemarks = await placemarkFromCoordinates(position.latitude, position.longitude);

      if (placemarks.isNotEmpty && mounted) {
        final cityNameFromDevice = placemarks.first.locality;
        if (cityNameFromDevice == null) throw 'Could not determine your city.';

        final matchingCity = _allCities.cast<CityModel?>().firstWhere((city) => city!.name.toLowerCase() == cityNameFromDevice.toLowerCase(), orElse: () => null);
        if (matchingCity != null) {
          await _selectCityAndProceed(matchingCity.name);
        } else {
          throw 'Your city "$cityNameFromDevice" is not yet supported.';
        }
      } else {
        throw 'Could not determine your location.';
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}'), backgroundColor: Colors.redAccent));
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userName = context.watch<AuthProvider>().user?.name;
    return Scaffold(
      backgroundColor: _solidGreenBg,
      body: SafeArea(
        child: GestureDetector(
          onTap: () => FocusScope.of(context).unfocus(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildGreeting(userName),
              _buildSearchBar(),
              Expanded(
                child: FutureBuilder<List<CityModel>>(
                  future: _citiesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting && _allCities.isEmpty) return Center(child: CircularProgressIndicator(color: _darkestGreenText));
                    if (snapshot.hasError) return Center(child: Text("Error: Could not load cities.", style: GoogleFonts.lato(color: _darkestGreenText)));
                    if (snapshot.hasData && snapshot.data!.isEmpty) return Center(child: Text("No cities available.", style: GoogleFonts.lato(color: _darkestGreenText)));
                    return CustomScrollView(
                      physics: const BouncingScrollPhysics(),
                      slivers: [
                        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(16.0, 24.0, 16.0, 8.0), child: _buildCurrentLocationButton())),
                        SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20.0, 24.0, 16.0, 8.0), child: Text("Or choose a city", style: GoogleFonts.poppins(color: _darkestGreenText, fontWeight: FontWeight.w600)))),
                        _filteredCities.isEmpty ? _buildEmptyStateSliver() : _buildCityListSliver(),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting(String? userName) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 32, 20, 20),
      child: Text((userName != null && userName.isNotEmpty) ? 'Welcome,\n$userName!' : 'Select Your City', style: GoogleFonts.montserrat(fontSize: 32, fontWeight: FontWeight.bold, color: _darkestGreenText, height: 1.2)).animate().fadeIn(delay: 200.ms, duration: 500.ms).slideX(begin: -0.2, curve: Curves.easeOutCubic),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchController,
        style: GoogleFonts.poppins(color: _darkestGreenText, fontWeight: FontWeight.w500),
        decoration: InputDecoration(
          hintText: 'Search city or area...',
          hintStyle: GoogleFonts.poppins(color: _darkestGreenText.withOpacity(0.6)),
          prefixIcon: Icon(Icons.search, color: _darkestGreenText.withOpacity(0.8)),
          suffixIcon: _searchController.text.isNotEmpty ? IconButton(icon: Icon(Icons.clear, color: _darkestGreenText.withOpacity(0.8)), onPressed: () => _searchController.clear()) : null,
          filled: true,
          fillColor: _white.withOpacity(0.8),
          contentPadding: const EdgeInsets.symmetric(vertical: 18.0),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide.none),
        ),
      ),
    ).animate().fadeIn(delay: 300.ms, duration: 500.ms);
  }

  Widget _buildCurrentLocationButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        icon: _isLocating ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white)) : Icon(Icons.my_location, color: Colors.white, size: 20),
        label: Text(_isLocating ? "Detecting..." : "Use My Current Location", style: GoogleFonts.poppins(color: _white, fontWeight: FontWeight.bold, fontSize: 15)),
        onPressed: _isLocating ? null : _getCurrentLocation,
        style: ElevatedButton.styleFrom(backgroundColor: _darkestGreenText, padding: const EdgeInsets.symmetric(vertical: 18), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.0)), elevation: 5, shadowColor: _darkestGreenText.withOpacity(0.4)),
      ),
    ).animate().slideY(begin: 0.5, delay: 400.ms, duration: 600.ms, curve: Curves.easeInOutCubic).fadeIn();
  }

  Widget _buildCityListItem(CityModel city, int index) {
    return Card(
      elevation: 6,
      shadowColor: Colors.black.withOpacity(0.2),
      margin: const EdgeInsets.symmetric(vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _selectCityAndProceed(city.name),
        splashColor: _darkestGreenText.withOpacity(0.2),
        child: Ink(
          height: 100,
          decoration: const BoxDecoration(color: Colors.black),
          child: Stack(
            fit: StackFit.expand,
            children: [
              CachedNetworkImage(
                imageUrl: city.imageUrl,
                fit: BoxFit.cover,
                placeholder: (context, url) => Container(color: _paleGreenBg),
                errorWidget: (context, url, error) => Container(color: _paleGreenBg, child: Icon(Icons.broken_image, color: _darkestGreenText.withOpacity(0.5), size: 40)),
              ),
              Container(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight, colors: [Colors.black.withOpacity(0.7), Colors.black.withOpacity(0.1)], stops: const [0.0, 0.8]))),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(city.name, style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: _white, shadows: [Shadow(blurRadius: 8, color: Colors.black.withOpacity(0.5))])),
                    Icon(Icons.chevron_right_rounded, color: _white, size: 32, shadows: [Shadow(blurRadius: 6, color: Colors.black.withOpacity(0.7))]),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ).animate().fadeIn(duration: 600.ms, delay: (100 * (index % 10)).ms).slideX(begin: -0.2, curve: Curves.easeOutCubic, delay: (100 * (index % 10)).ms);
  }

  Widget _buildCityListSliver() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16.0, 8.0, 16.0, 24.0),
      sliver: SliverList(delegate: SliverChildBuilderDelegate((context, index) => _buildCityListItem(_filteredCities[index], index), childCount: _filteredCities.length)),
    );
  }

  Widget _buildEmptyStateSliver() {
    return SliverFillRemaining(
      hasScrollBody: false,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.search_off, size: 80, color: _darkestGreenText.withOpacity(0.4)),
            const SizedBox(height: 16),
            Text("No Locations Found", style: GoogleFonts.montserrat(fontSize: 20, fontWeight: FontWeight.bold, color: _darkestGreenText)),
            const SizedBox(height: 8),
            Padding(padding: const EdgeInsets.symmetric(horizontal: 40.0), child: Text("We couldn't find any locations matching your search.", textAlign: TextAlign.center, style: GoogleFonts.lato(fontSize: 14, color: _darkestGreenText.withOpacity(0.7)))),
          ],
        ).animate().fadeIn(duration: 300.ms),
      ),
    );
  }
}