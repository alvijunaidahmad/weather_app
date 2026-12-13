import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const WeatherApp());
}

class WeatherApp extends StatelessWidget {
  const WeatherApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Weather App',
      home: const WeatherScreen(),
    );
  }
}

class WeatherScreen extends StatefulWidget {
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  final TextEditingController cityController = TextEditingController();

  String city = "";
  String temperature = "";
  String condition = "";
  String humidity = "";
  String windSpeed = "";
  String iconCode = "";

  final String apiKey =
      "0707354c5a809920bc317deb5b1c25ae"; // weather API actual key

  Future<void> getWeather() async {
    FocusScope.of(context).unfocus();

    String cityName = cityController.text.trim();

    if (cityName.isEmpty) return;

    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      setState(() {
        city = data["name"];
        iconCode = data["weather"][0]["icon"];
        temperature = data["main"]["temp"].toString();
        condition = data["weather"][0]["main"];
        humidity = data["main"]["humidity"].toString();
        windSpeed = data["wind"]["speed"].toString();
      });
    } else {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("City not found")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Weather App"), centerTitle: true),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF4FC3F7), Color(0xFF81D4FA)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(40),
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextField(
                  controller: cityController,
                  onChanged: (value) {
                    setState(() {
                      city = "";
                      temperature = "";
                      condition = "";
                      humidity = "";
                      windSpeed = "";
                      iconCode = "";
                    });
                  },
                  decoration: InputDecoration(
                    hintText: "Enter your city name",
                    hintStyle: const TextStyle(
                      color: Colors.grey,
                      fontSize: 16,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                ElevatedButton(
                  onPressed: getWeather,
                  child: const Text("Get Weather"),
                ),

                const SizedBox(height: 30),

                if (city.isNotEmpty) ...[
                  const Text(
                    "Current Weather",
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  const SizedBox(height: 15),

                  Text(
                    city,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  if (iconCode.isNotEmpty)
                    Image.network(
                      "https://openweathermap.org/img/wn/$iconCode@2x.png",
                      width: 100,
                      height: 100,
                    ),

                  Text(
                    "$temperature °C",
                    style: const TextStyle(fontSize: 30, color: Colors.white),
                  ),

                  Text(
                    condition,
                    style: const TextStyle(fontSize: 20, color: Colors.white),
                  ),

                  const SizedBox(height: 10),

                  Text(
                    "Humidity: $humidity%",
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),

                  Text(
                    "Wind Speed: $windSpeed m/s",
                    style: const TextStyle(fontSize: 18, color: Colors.white),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
