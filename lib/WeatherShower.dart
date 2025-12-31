import 'package:flutter/material.dart';

class WeatherShower extends StatelessWidget {
  final String time;
  final String weather;
  final IconData icon;
  
  const WeatherShower({
    super.key,
    required this.time,
    required this.weather,
    required this.icon,
   
    });

  @override
  Widget build(BuildContext context) {
    return Card(
                  elevation: 6,
                    child: Container(
                      width: 100,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        children: [
                          Text(time,
                          style:  const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                          ),
                      maxLines:1 ,
                      overflow:  TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 6),
                          Icon(icon,size: 30),
                          const SizedBox(height: 7),
                           Text(weather,
                          style: TextStyle(
                              fontSize: 14,
                          ),
                          ),
                        ],
                      ),
                    ),
                
    );
  }
}