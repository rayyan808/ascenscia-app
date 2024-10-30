import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class NotificationService {
  // Method to show a generic message notification
  void notifyClient(BuildContext context, String message) {
    _showSnackBar(context, message, Colors.blue);
  }

  // Method to show an error notification
  void notifyClientError(BuildContext context, String message) {
    _showSnackBar(context, message, Colors.red);
  }

  // Method to show a success notification
  void notifyClientSuccess(BuildContext context, String message) {
    _showSnackBar(context, message, Colors.green);
  }

  // Method to show a warning notification
  void notifyClientNegative(BuildContext context, String message) {
    _showSnackBar(context, message, Colors.orange);
  }

  // Private helper to display SnackBar with custom color
  void _showSnackBar(BuildContext context, String message, Color backgroundColor) {
    final snackBar = SnackBar(
      content: Text(message, style: TextStyle(color: Colors.white)),
      duration: Duration(seconds: 2),
      backgroundColor: backgroundColor,
      behavior: SnackBarBehavior.floating,
      margin: EdgeInsets.all(10),
    );
    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  // Method to play local audio
  Future<void> playLocalAudio(String path) async {
    final player = AudioPlayer();
    await player.play(AssetSource(path));
    player.onPlayerComplete.listen((_) {
      player.dispose();
    });
  }
}
