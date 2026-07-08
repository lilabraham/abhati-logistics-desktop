import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class CustomTextField extends StatelessWidget {
  final String hintText;
  final bool isPassword;
  final IconData? suffixIcon;

  const CustomTextField({
    super.key,
    required this.hintText,
    this.isPassword = false,
    this.suffixIcon,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      obscureText: isPassword, // Untuk menyembunyikan teks (titik-titik password)
      style: const TextStyle(color: AppColors.textMain),
      decoration: InputDecoration(
        hintText: hintText,
        hintStyle: const TextStyle(color: AppColors.textMuted),
        filled: true,
        fillColor: AppColors.background, // Background input abu-abu halus
        contentPadding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),

        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none, 
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: const BorderSide(color: AppColors.primaryOrange, width: 2),
        ),
        suffixIcon: suffixIcon != null 
            ? Icon(suffixIcon, color: AppColors.textMuted) 
            : null,
      ),
    );
  }
}