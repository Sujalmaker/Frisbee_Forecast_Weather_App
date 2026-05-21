import '../models/home_summary.dart';

class HomeViewModel {
  const HomeViewModel();

  HomeSummary get summaryData => const HomeSummary(
        temperature: 12,
        weatherDescription: 'Strong Winds,\nHeavy Rain',
        weeklyAverageTemp: 14,

        frisbeeScore: 6,
        scoreRating: 'Good',

        hourlyForecast: [
          HourlyForecast(
            time: 'Now',
            iconType: WeatherIconType.rain,
            temperature: 12,
            rainChance: 70,
          ),
          HourlyForecast(
            time: '12:00',
            iconType: WeatherIconType.storm,
            temperature: 11,
            rainChance: 75,
          ),
          HourlyForecast(
            time: '13:00',
            iconType: WeatherIconType.rain,
            temperature: 12,
            rainChance: 35,
          ),
          HourlyForecast(
            time: '14:00',
            iconType: WeatherIconType.rain,
            temperature: 12,
            rainChance: 15,
          ),
          HourlyForecast(
            time: '15:00',
            iconType: WeatherIconType.sun,
            temperature: 13,
            rainChance: 5,
          ),
          HourlyForecast(
            time: '16:00',
            iconType: WeatherIconType.sun,
            temperature: 12,
            rainChance: 0,
          ),
        ],

        windSpeed: 36,
        windDirection: 'N',

        windForecast: [36, 30, 26, 29, 21, 37, 34],

        tip: 'Throw with the wind on long hucks. Forehands hold their line into a crosswind.',
      );
}