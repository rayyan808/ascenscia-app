import '/app/app_config.dart';
import 'package:ascenscia/app/app_enum.dart';
import 'package:ascenscia/app/ui_constants.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';

class AppStateHandler extends StatelessWidget {
  final VoidCallback onRetry;
  final Widget child;
  final LoadingState state;
  final String errorMsg = "";
  AppStateHandler(
      {required this.child, required this.state, required this.onRetry});
  @override
  Widget build(BuildContext context) {
    if (state == LoadingState.waiting) {
      return Center(
        child: LoadingStateWidget(),
      );
    }
    if (state == LoadingState.error) {
      return ErrorrStateWidget(onRetry: onRetry);
    }
    if (state == LoadingState.paused) {
      return PausedStateWidget();
    }
    if (state == LoadingState.empty) {
      return EmptyStateWidget(onRetry: onRetry);
    }
    if (state == LoadingState.noInternet) {
      return NotConnectionStateWidget(onRetry: onRetry);
    }
    return child;
  }
}

class LoadingStateWidget extends StatelessWidget {
  LoadingStateWidget();
  String loadingMsg = "";
  @override
  Widget build(BuildContext context) {
    return Column(
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 50,
        ),
        Container(
            height: 100,
            width: 100,
            child: Lottie.asset('assets/lottie/loading.json')),
        SizedBox(
          height: 30,
        ),
        Text(
          "Loading",
          style: Theme.of(context).textTheme.displayLarge,
        ),
        Text("${LoadingConfig.msg}",
            style: Theme.of(context).textTheme.bodySmall)
      ],
    );
  }
}

class PausedStateWidget extends StatelessWidget {
  PausedStateWidget();
  String loadingMsg = "";
  @override
  Widget build(BuildContext context) {
    return Column(
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 100,
        ),
        Container(
            height: 30,
            width: 100,
            child: Icon(Icons.pause_circle, color: Theme.of(context).colorScheme.secondary,)),
        SizedBox(
          height: 5,
        ),
        Text(
          "This workflow is paused",
          style: Theme.of(context).textTheme.displayLarge,
        ),
      ],
    );
  }
}

class ErrorrStateWidget extends StatelessWidget {
  final Function() onRetry;
  ErrorrStateWidget({required this.onRetry});
  String errorMsg = "";
  @override
  Widget build(BuildContext context) {
    return Column(
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        SizedBox(
          height: 50,
        ),
        Container(
            height: 100,
            width: 100,
            child: Lottie.asset('assets/lottie/error.json')),
        SizedBox(
          height: 30,
        ),
        Text(
          "Sorry..\n We encountered an error",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayLarge,
        ),
        SizedBox(
          height: 10,
        ),
        Text(
          "${ErrorConfig.errorMessage}",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        SizedBox(
          height: 30,
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            primary: Theme.of(context).colorScheme.primary,
          ),
          onPressed: onRetry,
          child: Text(
            "Retry",
            style: Theme.of(context).textTheme.button,
          ),
        )
      ],
    );
  }
}

class EmptyStateWidget extends StatelessWidget {
  final Function() onRetry;
  EmptyStateWidget({required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Column(
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
            height: 200,
            width: 200,
            child: Lottie.asset('assets/lottie/empty.json')),
        SizedBox(
          height: 30,
        ),
        Text(
          "Huh..\n It looks quiet in here",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayLarge,
        ),
        SizedBox(
          height: 30,
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            primary: Theme.of(context).colorScheme.primary,
          ),
          onPressed: onRetry,
          child: Text(
            "Retry",
            style: Theme.of(context).textTheme.button,
          ),
        )
      ],
    );
  }
}

class NotConnectionStateWidget extends StatelessWidget {
  final Function() onRetry;
  NotConnectionStateWidget({required this.onRetry});
  @override
  Widget build(BuildContext context) {
    return Column(
      // mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Container(
            height: 200,
            width: 200,
            child: Lottie.asset('assets/lottie/nointernet.json')),
        SizedBox(
          height: 30,
        ),
        Text(
          "Huh..\n Check your internet",
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.displayLarge,
        ),
        SizedBox(
          height: 30,
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            primary: Theme.of(context).colorScheme.primary,
          ),
          onPressed: onRetry,
          child: Text(
            "Retry",
            style: Theme.of(context).textTheme.button,
          ),
        )
      ],
    );
  }
}
