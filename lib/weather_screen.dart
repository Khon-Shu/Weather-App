import 'dart:convert';
import 'dart:ui';
import 'package:intl/intl.dart';
import 'package:weather_app/secrets.dart';
import 'WeatherShower.dart';
import 'package:flutter/material.dart';
import 'Additionalinfo.dart';
import 'package:http/http.dart' as http;


class WeatherScreen extends StatefulWidget{
  const WeatherScreen({super.key});

  @override
  State<WeatherScreen> createState() => _WeatherScreenState();
}

class _WeatherScreenState extends State<WeatherScreen> {
  late Future<Map<String,dynamic>> weather;

  Future<Map<String, dynamic>> getCurrentWeather() async{
    try{
      final String cityname = 'Kathmandu';
      final res = await http.get(Uri.parse(
        'https://api.openweathermap.org/data/2.5/forecast?q=$cityname&APPID=$openweatherApiKey',
        ),
      );

      final data = jsonDecode(res.body);

      if(data['cod']  != '200'){ // check the cod number in the API
        throw 'Failed to load data';
      }
      return data;
      }
      catch (e){
        throw e.toString();
      }
      
  }

  @override
  void initState() {
    
    super.initState();
    weather= getCurrentWeather();
  }

  @override
  Widget build(BuildContext context) {
   return Scaffold(
    appBar: AppBar(
      title: const Text('Weather Application'),
      centerTitle: true,
      titleTextStyle: TextStyle(
        fontWeight: FontWeight.bold,
        fontSize: 20,
      ),
      actions: [          
           IconButton(
            onPressed: () {
              setState(() {
                weather = getCurrentWeather();
              });
            
            },
             icon: Icon(Icons.refresh),
          ),
      ],
    ),
    body: 
   FutureBuilder(
    future:weather, 
    builder: (context, snapshot) {
      print(snapshot); //class used to handle state in a class
      if(snapshot.connectionState == ConnectionState.waiting){
        return Center(child: CircularProgressIndicator.adaptive());
      }
      if(snapshot.hasError){
        return Center(child: Text('Error: ${snapshot.error.toString()}'));
      }
      final data = snapshot.data!;
      final currentweatherdata = data['list'][0];
      final currentTemp = currentweatherdata['main']['temp'] - 273.15;
      final currentsky = currentweatherdata['weather'][0]['main'];
      final currentPressure = currentweatherdata['main']['pressure'];
      final currenthumidity = currentweatherdata['main']['humidity'];
      final currentwinds = currentweatherdata['wind']['speed'];

      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            //main card
            SizedBox(
              width: double.infinity,
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 5, 
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 5,
                       sigmaY: 5),
                    child: Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          Text('${currentTemp.toStringAsFixed(2)} C',
                          style: TextStyle(
                            fontSize: 32, 
                          fontWeight:FontWeight.bold,
                          color: Colors.white),
                          ),
                          const SizedBox(height: 15),
                          Icon(
                            currentsky == 'Clouds'? Icons.cloud: currentsky == 'Rain'?  Icons.beach_access:
                            Icons.sunny,
                             size: 64),
                             const SizedBox(height: 15),
                            Text(currentsky ,
                              style: TextStyle(
                                fontSize: 20
                              ),)
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
            //forecast Cards
             const Text("Weather Forecast",
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 24,
                      ),
                      ),
                      const SizedBox(height: 10),
         
            SizedBox(
              height: 110,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: 5,
                itemBuilder: (context, index){
                  final hourlyforecast = data['list'][index+1];
                  final iconweather = data['list'][index+1]['weather'][0]['main'];
                  final time = DateTime.parse(hourlyforecast['dt_txt']);
                    return WeatherShower(
                      weather: '${(hourlyforecast['main']['temp']-273.5).toStringAsFixed(2)}° F', 
                      time: DateFormat.j().format(time),
                       icon: iconweather == 'Clouds'?Icons.cloud 
                              :iconweather == 'Rain'? Icons.beach_access:
                            Icons.sunny);
                }
                ),
            ),
            const SizedBox(height: 20),
            Text("Additional Information ",
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold
            )
            ),
            const SizedBox(height: 20),
            Row( 
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                    AdditionalInfo(
                      icon: Icons.water_drop,
                      label: 'Humidity',
                      value:  '${currenthumidity.toString()} %',
                    ),
                    AdditionalInfo(
                      icon: Icons.air,
                      label: 'Wind',
                      value: '${currentwinds.toString()} km/h',
                    ),
                    AdditionalInfo(
                      icon: Icons.beach_access,
                      label: 'Pressure',
                      value: currentPressure.toString(),
                    ),       
              ],
            )
          ],
        ),
      );
    },
    ),
   );


  }
}

