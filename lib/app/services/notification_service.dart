import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';

class NotificationService {
  // Method to show a generic message notification
  void notifyClient(BuildContext context, String message) {
    _showSnackBar(context, message, Theme.of(context).colorScheme.primary);
  }

  // Method to show an error notification
  void notifyClientError(BuildContext context, String message) {
    _showSnackBar(context, message, Colors.red);
  }

  // Method to show a success notification
  void notifyClientSuccess(BuildContext context, String message) {
    _showSnackBar(context, message, Color.fromARGB(255, 5, 130, 9));
  }

  // Method to show a warning notification
  void notifyClientNegative(BuildContext context, String message) {
    _showSnackBar(context, message, Theme.of(context).colorScheme.primary);
  }

  // Private helper to display SnackBar with custom color
  void _showSnackBar(
      BuildContext context, String message, Color backgroundColor) {
    OverlayEntry? overlayEntry;
    final overlay = Overlay.of(context);

    overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        top: 10,
        left: 10,
        right: 10,
        child: SafeArea(
          child: Material(
            borderRadius: BorderRadius.circular(10.0),
            child: AnimatedContainer(
              duration: Duration(milliseconds: 300),
              decoration: BoxDecoration(
                  color: backgroundColor,
                  borderRadius: BorderRadius.circular(10.0)),
              padding:
                  const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8.0, vertical: 8.0),
                      child: Text(
                        message,
                        style: TextStyle(color: Colors.white, fontSize: 16.0),
                        softWrap: true,
                      ),
                    ),
                  ),
                  IconButton(
                      icon: Icon(Icons.close, color: Colors.white),
                      onPressed: () {
                        if (overlayEntry != null) {
                          overlayEntry?.remove();
                          overlayEntry = null;
                        }
                      })
                ],
              ),
            ),
          ),
        ),
      ),
    );

    if (overlayEntry != null) {
      overlay.insert(overlayEntry!);
    }

    
    Future.delayed(const Duration(seconds: 2), () {
      overlayEntry?.remove();
    });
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
