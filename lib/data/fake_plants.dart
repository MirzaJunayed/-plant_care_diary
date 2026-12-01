import '../domain/models/plant.dart';

const List<Plant> fakePlants = [
  Plant(
    id: '1',
    name: 'Monstera',
    type: 'Indoor plant',
    wateringSchedule: 'Water today',
    sunlight: 'Indirect sunlight',
    description: 'A tropical plant with large green leaves.',
  ),

  Plant(
    id: '2',
    name: 'Snake Plant',
    type: 'Low maintenance',
    wateringSchedule: 'Water in 3 days',
    sunlight: 'Low to bright indirect light',
    description: 'An easy-care indoor plant.',
  ),

  Plant(
    id: '3',
    name: 'Peace Lily',
    type: 'Flowering plant',
    wateringSchedule: 'Water tomorrow',
    sunlight: 'Bright indirect sunlight',
    description: 'A beautiful plant with white flowers.',
  ),

  Plant(
    id: '4',
    name: 'Aloe Vera',
    type: 'Succulent',
    wateringSchedule: 'Water in 7 days',
    sunlight: 'Bright indirect sunlight',
    description: 'A popular medicinal succulent.',
  ),
];
