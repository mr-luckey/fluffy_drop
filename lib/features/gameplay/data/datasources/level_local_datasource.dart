import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:fluffy_drop/features/gameplay/data/models/level_config_dto.dart';
import 'package:fluffy_drop/features/gameplay/domain/entities/level_config.dart';

class LevelLocalDatasource {
  LevelLocalDatasource({LevelConfigMapper? mapper})
      : _mapper = mapper ?? const LevelConfigMapper();

  final LevelConfigMapper _mapper;

  Future<LevelConfig> loadLevel(int id) async {
    final path = 'assets/levels/level_${id.toString().padLeft(3, '0')}.json';
    final raw = await rootBundle.loadString(path);
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return _mapper.fromJson(json);
  }
}
