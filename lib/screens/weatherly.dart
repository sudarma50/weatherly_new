import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class Weatherly extends StatefulWidget {
  const Weatherly({super.key});

  @override
  State<Weatherly> createState() => _WeatherlyState();
}

class _WeatherlyState extends State<Weatherly> {
  final TextEditingController _cityController = TextEditingController();
  String city = "Bali";
  double temperature = 0;
  String description = "";
  String iconCode = "";
  int humidity = 0;
  double windSpeed = 0;
  int pressure = 0;
  double feelsLike = 0;
  int visibility = 0;
  List<dynamic> forecast = [];

  Future<void> fetchWeather(String cityName) async {
    const apiKey = "9e12eb400e3f95a797f74973d526bf47";
    final currentUrl =
        "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric";
    final forecastUrl =
        "https://api.openweathermap.org/data/2.5/forecast?q=$cityName&appid=$apiKey&units=metric";

    try {
      final currentResponse = await http.get(Uri.parse(currentUrl));
      final forecastResponse = await http.get(Uri.parse(forecastUrl));

      if (currentResponse.statusCode == 200 &&
          forecastResponse.statusCode == 200) {
        final currentData = json.decode(currentResponse.body);
        final forecastData = json.decode(forecastResponse.body);

        final List<dynamic> dailyForecast = forecastData["list"]
            .where((item) => item["dt_txt"].toString().contains("12:00:00"))
            .toList();

        setState(() {
          city = currentData["name"];
          temperature = currentData["main"]["temp"];
          description = currentData["weather"][0]["description"];
          iconCode = currentData["weather"][0]["icon"];
          humidity = currentData["main"]["humidity"];
          windSpeed = currentData["wind"]["speed"];
          pressure = currentData["main"]["pressure"];
          feelsLike = currentData["main"]["feels_like"];
          visibility = (currentData["visibility"] / 1000).toInt();
          forecast = dailyForecast;
        });
      }
    } catch (e) {
      print("Error: $e");
    }
  }

  @override
  void initState() {
    super.initState();
    fetchWeather(city);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Animated background gradient
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _getGradientColors(),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  // Premium search bar
                  _buildSearchBar(),

                  const SizedBox(height: 18),

                  // Main scrollable content
                  Flexible(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      child: Column(
                        children: [
                          // Current weather card
                          _buildCurrentWeatherCard(),

                          const SizedBox(height: 16),

                          // Details grid (2x2)
                          _buildDetailsGrid(),

                          const SizedBox(height: 16),

                          // Forecast section
                          _buildForecastSection(),

                          const SizedBox(height: 16),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Search bar dengan design premium
  Widget _buildSearchBar() {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.15),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          const SizedBox(width: 16),
          const Icon(Icons.location_on, color: Colors.white70, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: _cityController,
              textInputAction: TextInputAction.search,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
              decoration: const InputDecoration(
                hintText: "Cari kota",
                hintStyle: TextStyle(color: Colors.white54),
                border: InputBorder.none,
              ),
              onSubmitted: (value) {
                if (value.trim().isNotEmpty) {
                  fetchWeather(value.trim());
                  _cityController.clear();
                }
              },
            ),
          ),
          IconButton(
            icon: const Icon(Icons.search, color: Colors.white70),
            onPressed: () {
              final text = _cityController.text.trim();
              if (text.isNotEmpty) {
                fetchWeather(text);
                _cityController.clear();
              }
            },
          ),
        ],
      ),
    );
  }

  // Current weather card dengan layout menarik
  Widget _buildCurrentWeatherCard() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // City name
          Text(
            city,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),

          // Weather description
          Text(
            description.toUpperCase(),
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 13,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 20),

          // Temperature section dengan icon trendy
          if (iconCode.isNotEmpty)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Icon dengan efek glow
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: _getIconColor().withOpacity(0.4),
                        blurRadius: 40,
                        spreadRadius: 10,
                      ),
                    ],
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Background glow circle
                      Container(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              _getIconColor().withOpacity(0.2),
                              Colors.transparent,
                            ],
                          ),
                        ),
                      ),
                      // Icon cuaca
                      Image.network(
                        "https://openweathermap.org/img/wn/$iconCode@4x.png",
                        width: 100,
                        height: 100,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 20),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Temperature
                    ShaderMask(
                      shaderCallback: (bounds) {
                        return LinearGradient(
                          colors: [Colors.white, Colors.white.withOpacity(0.8)],
                        ).createShader(bounds);
                      },
                      child: Text(
                        "${temperature.toStringAsFixed(0)}°",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 72,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    // Feels like
                    Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.1),
                        ),
                      ),
                      child: Text(
                        "Terasa ${feelsLike.toStringAsFixed(0)}°",
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.7),
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
        ],
      ),
    );
  }

  // Grid detail cuaca 2x2
  Widget _buildDetailsGrid() {
    return GridView.count(
      crossAxisCount: 2,
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      children: [
        _buildDetailCard(
          icon: Icons.water_drop,
          label: "Kelembaban",
          value: "$humidity%",
          color: Colors.lightBlue,
        ),
        _buildDetailCard(
          icon: Icons.air,
          label: "Kecepatan Angin",
          value: "${windSpeed.toStringAsFixed(1)} m/s",
          color: Colors.cyan,
        ),
        _buildDetailCard(
          icon: Icons.speed,
          label: "Tekanan",
          value: "$pressure hPa",
          color: Colors.purple,
        ),
        _buildDetailCard(
          icon: Icons.visibility,
          label: "Visibilitas",
          value: "$visibility km",
          color: Colors.orange,
        ),
      ],
    );
  }

  // Card detail individual
  Widget _buildDetailCard({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.12),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // Forecast section
  Widget _buildForecastSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Perkiraan 5 Hari",
          style: TextStyle(
            color: Colors.white.withOpacity(0.95),
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 140,
          child: forecast.isEmpty
              ? const Center(
                  child: CircularProgressIndicator(color: Colors.white70),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: forecast.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 10),
                  itemBuilder: (context, index) {
                    final day = forecast[index];
                    final date = day["dt_txt"].toString().split(" ")[0];
                    final temp = double.parse(
                      day["main"]["temp"].toString(),
                    ).toStringAsFixed(0);
                    final icon = day["weather"][0]["icon"];
                    return Container(
                      width: 110,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            date,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.8),
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Image.network(
                            "https://openweathermap.org/img/wn/$icon@2x.png",
                            width: 45,
                            height: 45,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "$temp°",
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // Gradient colors berdasarkan kondisi cuaca
  List<Color> _getGradientColors() {
    if (iconCode.contains('01') || iconCode.contains('02')) {
      // Cerah
      return [const Color(0xFF3A7BD5), const Color(0xFF00d2ff)];
    } else if (iconCode.contains('03') || iconCode.contains('04')) {
      // Berawan
      return [const Color(0xFF667eea), const Color(0xFF764ba2)];
    } else if (iconCode.contains('09') ||
        iconCode.contains('10') ||
        iconCode.contains('11')) {
      // Hujan
      return [const Color(0xFF4a5568), const Color(0xFF2d3748)];
    } else {
      // Default
      return [const Color(0xFF3A7BD5), const Color(0xFF00d2ff)];
    }
  }

  // Helper function untuk mendapatkan warna icon
  Color _getIconColor() {
    if (iconCode.contains('01') || iconCode.contains('02')) {
      // Cerah - Kuning/Orange
      return const Color(0xFFFFB84D);
    } else if (iconCode.contains('03') || iconCode.contains('04')) {
      // Berawan - Abu-abu
      return const Color(0xFFB8B8D1);
    } else if (iconCode.contains('09') || iconCode.contains('10')) {
      // Hujan - Biru
      return const Color(0xFF6DD5ED);
    } else if (iconCode.contains('11')) {
      // Badai - Ungu
      return const Color(0xFF9B59B6);
    } else if (iconCode.contains('13')) {
      // Salju - Putih/Biru muda
      return const Color(0xFFE3F2FD);
    } else {
      // Default
      return const Color(0xFFFFB84D);
    }
  }
}
