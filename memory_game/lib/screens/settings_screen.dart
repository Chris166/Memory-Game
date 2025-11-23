import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/game_service.dart';
import '../services/audio_service.dart';
import '../models/game_settings.dart';
import '../models/game_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late GameSettings _settings;
  final TextEditingController _playerNameController = TextEditingController();
  
  @override
  void initState() {
    super.initState();
    final gameService = Provider.of<GameService>(context, listen: false);
    _settings = gameService.settings;
  }
  
  @override
  void dispose() {
    _playerNameController.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    final gameService = Provider.of<GameService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Game Difficulty
            _buildSectionTitle('Трудност'),
            _buildDifficultySelection(context),
            
            const SizedBox(height: 24),
            
            // Theme Selection
            _buildSectionTitle('Тема'),
            _buildThemeSelection(context),
            
            const SizedBox(height: 24),
            
            // Timer Settings
            _buildSectionTitle('Таймер'),
            _buildTimerSettings(),
            
            const SizedBox(height: 24),
            
            // Sound Settings
            _buildSectionTitle('Звук'),
            _buildSoundSettings(),
            
            const SizedBox(height: 24),
            
            // Multiplayer Settings
            _buildSectionTitle('Мултиплейър'),
            _buildMultiplayerSettings(),
            
            if (_settings.multiplayerEnabled) ...[
              const SizedBox(height: 16),
              _buildPlayerManagement(context, gameService),
            ],
            
            const SizedBox(height: 24),
            
            // Visual Settings
            _buildSectionTitle('Визуални настройки'),
            _buildVisualSettings(),
            
            const SizedBox(height: 32),
            
            // Save Button with extra bottom padding
            Padding(
              padding: const EdgeInsets.only(bottom: 48.0),
              child: Center(
                child: ElevatedButton(
                  onPressed: () async {
                    AudioService().playSound(SoundType.click);
                    
                    await gameService.updateSettings(_settings);
                    if (mounted) {
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(200, 50),
                  ),
                  child: const Text(
                    'ЗАПАЗИ НАСТРОЙКИ',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }
  
  Widget _buildDifficultySelection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            RadioListTile<GameDifficulty>(
              title: const Text('Лесно (4x2)'),
              subtitle: const Text('8 карти'),
              value: GameDifficulty.easy,
              groupValue: _settings.difficulty,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(difficulty: value);
                });
              },
            ),
            RadioListTile<GameDifficulty>(
              title: const Text('Средно (4x4)'),
              subtitle: const Text('16 карти'),
              value: GameDifficulty.medium,
              groupValue: _settings.difficulty,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(difficulty: value);
                });
              },
            ),
            RadioListTile<GameDifficulty>(
              title: const Text('Трудно (6x4)'),
              subtitle: const Text('24 карти'),
              value: GameDifficulty.hard,
              groupValue: _settings.difficulty,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(difficulty: value);
                });
              },
            ),
            RadioListTile<GameDifficulty>(
              title: const Text('Експерт (6x6)'),
              subtitle: const Text('36 карти'),
              value: GameDifficulty.expert,
              groupValue: _settings.difficulty,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(difficulty: value);
                });
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildThemeSelection(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: GameTheme.availableThemes.map((theme) {
            return RadioListTile<String>(
              title: Text(theme.name),
              value: theme.name,
              groupValue: _settings.themeKey,
              secondary: Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: theme.primaryColor,
                  shape: BoxShape.circle,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(themeKey: value);
                });
              },
            );
          }).toList(),
        ),
      ),
    );
  }
  
  Widget _buildTimerSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Ограничено време'),
              subtitle: const Text('Ще приключи играта, когато времето изтече'),
              value: _settings.timerEnabled,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(timerEnabled: value);
                });
              },
            ),
            if (_settings.timerEnabled) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Време (секунди): '),
                  Expanded(
                    child: Slider(
                      value: _settings.timerSeconds.toDouble(),
                      min: 30,
                      max: 300,
                      divisions: 27,
                      label: _settings.timerSeconds.toString(),
                      onChanged: (value) {
                        setState(() {
                          _settings = _settings.copyWith(
                            timerSeconds: value.round(),
                          );
                        });
                      },
                    ),
                  ),
                  Text(_settings.timerSeconds.toString()),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildSoundSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Звукови ефекти'),
              subtitle: const Text('Звуци при кликване и игрови събития'),
              value: _settings.soundEnabled,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(soundEnabled: value);
                });
              },
            ),
            SwitchListTile(
              title: const Text('Музика'),
              subtitle: const Text('Фонова музика по време на игра'),
              value: _settings.musicEnabled,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(musicEnabled: value);
                });
              },
            ),
            SwitchListTile(
              title: const Text('Вибрация'),
              subtitle: const Text('Вибрация при докосване на карти'),
              value: _settings.vibrationEnabled,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(vibrationEnabled: value);
                });
              },
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildMultiplayerSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            SwitchListTile(
              title: const Text('Включи мултиплейър'),
              subtitle: const Text('Играй с приятели на същото устройство'),
              value: _settings.multiplayerEnabled,
              onChanged: (value) {
                setState(() {
                  _settings = _settings.copyWith(multiplayerEnabled: value);
                });
              },
            ),
            if (_settings.multiplayerEnabled) ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Брой играчи: '),
                  Expanded(
                    child: Slider(
                      value: _settings.numberOfPlayers.toDouble(),
                      min: 2,
                      max: 4,
                      divisions: 2,
                      label: _settings.numberOfPlayers.toString(),
                      onChanged: (value) {
                        setState(() {
                          _settings = _settings.copyWith(
                            numberOfPlayers: value.round(),
                          );
                        });
                      },
                    ),
                  ),
                  Text(_settings.numberOfPlayers.toString()),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  Widget _buildPlayerManagement(BuildContext context, GameService gameService) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Управление на играчите',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: gameService.players.length,
              itemBuilder: (context, index) {
                final player = gameService.players[index];
                final isCurrentPlayer = index == gameService.currentPlayerIndex;
                
                return ListTile(
                  title: Text(player.name),
                  subtitle: isCurrentPlayer 
                      ? const Text('Текущ играч', style: TextStyle(color: Colors.green))
                      : null,
                  trailing: isCurrentPlayer
                      ? const Icon(Icons.check_circle, color: Colors.green)
                      : IconButton(
                          icon: const Icon(Icons.person_outlined),
                          onPressed: () {
                            gameService.switchPlayer(player.name);
                          },
                        ),
                );
              },
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _playerNameController,
                    decoration: const InputDecoration(
                      labelText: 'Име на нов играч',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.add_circle),
                  onPressed: () {
                    if (_playerNameController.text.isNotEmpty) {
                      gameService.addPlayer(_playerNameController.text);
                      _playerNameController.clear();
                    }
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildVisualSettings() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SwitchListTile(
          title: const Text('Анимации'),
          subtitle: const Text('Ефекти и анимации по време на игра'),
          value: _settings.animationsEnabled,
          onChanged: (value) {
            setState(() {
              _settings = _settings.copyWith(animationsEnabled: value);
            });
          },
        ),
      ),
    );
  }
}