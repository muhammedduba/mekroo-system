import 'package:flutter/material.dart';
import 'package:mekroo/app/configs/theme/app_colors.dart';
import 'package:mekroo/app/configs/theme/app_text_style.dart';

Future<T?> showAlertDialog<T>({
  required BuildContext context,
  required String title,
  required String defaultActionText,
  required T Function()? onPressedConfirm,
  String? content,
  Widget? contentWidget,
  String? cancelActionText,
  Color? confirmButtonColor,
  bool? isTypeDelete = true,
  Key? key,
}) async {
  return showDialog<T>(
    context: context,
    builder: (dialogContext) {
      return AlertDialog(
        key: key,
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: context.titleLarge.copyWith(fontSize: 16)),
            IconButton(
              icon: const Icon(Icons.close),
              onPressed: () => Navigator.of(dialogContext).pop(null),
            ),
          ],
        ),
        content: content != null ? Text(content) : contentWidget,
        actions: <Widget>[
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: confirmButtonColor ?? AppColors.primary,
            ),
            onPressed: () {
              if (onPressedConfirm != null) {
                final result = onPressedConfirm();
                Navigator.of(dialogContext).pop(result);
              }
            },
            child: Text(
              defaultActionText,
              style: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
          if (cancelActionText != null)
            isTypeDelete == true
                ? OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(null),
                    child: Text(
                      cancelActionText,
                      style: const TextStyle(fontWeight: FontWeight.w900),
                    ),
                  )
                : TextButton(
                    onPressed: () => Navigator.of(dialogContext).pop(null),
                    child: Text(
                      cancelActionText,
                      style: const TextStyle(
                        fontWeight: FontWeight.w900,
                        color: AppColors.black,
                      ),
                    ),
                  ),
        ],
      );
    },
  );
}
