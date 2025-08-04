import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:google_fonts/google_fonts.dart';

void main() => runApp(MyFriendWeatherApp());

class MyFriendWeatherApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Friend Weather',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        textTheme: GoogleFonts.montserratTextTheme(),
      ),
      home: WeatherFriendPage(),
    );
  }
}

class WeatherFriendPage extends StatefulWidget {
  @override
  _WeatherFriendPageState createState() => _WeatherFriendPageState();
}

class _WeatherFriendPageState extends State<WeatherFriendPage> {
  String city = "Pokhara";
  String apiKey = "1d937691bf8d011eb910bca63d3e2025";
  final TextEditingController _controller = TextEditingController();

  late Future<Map<String, dynamic>> weatherFuture;

  Future<Map<String, dynamic>> fetchWeather(String cityName) async {
    final url =
        "https://api.openweathermap.org/data/2.5/weather?q=$cityName&appid=$apiKey&units=metric";

    try {
      final response = await http.get(Uri.parse(url)).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        return json.decode(response.body);
      } else {
        throw Exception("City not found");
      }
    } catch (e) {
      throw Exception("Check your internet connection or try again later.");
    }
  }

  @override
  void initState() {
    super.initState();
    weatherFuture = fetchWeather(city);
  }

  void _search() {
    final input = _controller.text.trim();
    if (input.isNotEmpty) {
      setState(() {
        city = input;
        weatherFuture = fetchWeather(city);
      });
      FocusScope.of(context).unfocus(); // Hide keyboard
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage("assets/bg_sky.jpg"),
            fit: BoxFit.cover,
          ),
        ),
        child: Column(
          children: [
            SizedBox(height: 40),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _buildSearchBar(),
            ),
            Expanded(
              child: FutureBuilder<Map<String, dynamic>>(
                future: weatherFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return Center(child: CircularProgressIndicator(color: Colors.white));
                  } else if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        snapshot.error.toString().replaceAll('Exception: ', ''),
                        style: TextStyle(color: Colors.red, fontSize: 18),
                      ),
                    );
                  } else if (snapshot.hasData) {
                    return _buildWeatherCard(snapshot.data!);
                  } else {
                    return Center(child: Text('No data'));
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _controller,
            onSubmitted: (_) => _search(),
            style: TextStyle(color: Colors.black),
            decoration: InputDecoration(
              hintText: 'Enter city name...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),
        SizedBox(width: 10),
        ElevatedButton(
          onPressed: _search,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blueAccent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
          child: Text("Go"),
        ),
      ],
    );
  }

  Widget _buildWeatherCard(Map<String, dynamic> data) {
    final iconCode = data['weather'][0]['icon'];
    final iconUrl = "https://openweathermap.org/img/wn/$iconCode@2x.png";

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Card(
        elevation: 12,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                "Hello ${city[0].toUpperCase()}${city.substring(1)}!",
                style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 12),
              Image.network(iconUrl, width: 90),
              Text(
                data['weather'][0]['description'].toString().toUpperCase(),
                style: TextStyle(fontSize: 18, color: Colors.black54),
              ),
              SizedBox(height: 16),
              Text(
                "${data['main']['temp']}°C",
                style: TextStyle(fontSize: 54, color: Colors.blueAccent),
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _infoTile(Icons.water_drop, "Humidity", "${data['main']['humidity']}%"),
                  _infoTile(Icons.air, "Wind", "${data['wind']['speed']} m/s"),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoTile(IconData icon, String label, String value) {
    return Column(
      children: [
        Icon(icon, color: Colors.blueAccent, size: 28),
        SizedBox(height: 6),
        Text(label, style: TextStyle(fontWeight: FontWeight.w500)),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      ],
    );
  }
}
