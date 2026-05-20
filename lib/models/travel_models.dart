import 'package:flutter/material.dart';

enum RoutePace {
  chill('Rahat', Icons.self_improvement_rounded),
  balanced('Dengeli', Icons.speed_rounded),
  intense('Yuksek tempo', Icons.local_fire_department_rounded);

  const RoutePace(this.label, this.icon);

  final String label;
  final IconData icon;
}

class TravelCity {
  const TravelCity({
    required this.id,
    required this.name,
    required this.country,
    required this.tagline,
    required this.accent,
    required this.deepAccent,
    required this.averageDailyBudget,
    required this.bestFor,
    required this.routes,
  });

  final String id;
  final String name;
  final String country;
  final String tagline;
  final Color accent;
  final Color deepAccent;
  final int averageDailyBudget;
  final List<String> bestFor;
  final List<CityRoute> routes;
}

class CityRoute {
  const CityRoute({
    required this.id,
    required this.title,
    required this.mood,
    required this.description,
    required this.distanceKm,
    required this.minutes,
    required this.budget,
    required this.difficulty,
    required this.pace,
    required this.stops,
    required this.tags,
    required this.seed,
  });

  final String id;
  final String title;
  final String mood;
  final String description;
  final double distanceKm;
  final int minutes;
  final int budget;
  final int difficulty;
  final RoutePace pace;
  final List<RouteStop> stops;
  final List<String> tags;
  final int seed;
}

class RouteStop {
  const RouteStop({
    required this.name,
    required this.category,
    required this.estimatedCost,
    required this.minutes,
    required this.icon,
  });

  final String name;
  final String category;
  final int estimatedCost;
  final int minutes;
  final IconData icon;
}
