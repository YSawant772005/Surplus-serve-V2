import 'package:flutter/material.dart';

// Primary Colors — modern teal
const Color kPrimaryColor = Color(0xFF0F766E);
const Color kPrimaryLight = Color(0xFF14B8A6);
const Color kPrimaryDark = Color(0xFF134E4A);

// Accent Colors — warm amber + blue
const Color kAccentColor = Color(0xFFF59E0B);
const Color kSecondaryColor = Color(0xFF2563EB);

// Background Colors
const Color kBackgroundColor = Color(0xFFF6F8F7);
const Color kCardColor = Colors.white;

// Text Colors
const Color kTextPrimary = Color(0xFF0F172A);
const Color kTextSecondary = Color(0xFF64748B);

// Status Colors
const Color kSuccessColor = Color(0xFF10B981);
const Color kWarningColor = Color(0xFFF59E0B);
const Color kErrorColor = Color(0xFFEF4444);
const Color kInfoColor = Color(0xFF3B82F6);

// Gradients
const LinearGradient kPrimaryGradient = LinearGradient(
  colors: [kPrimaryLight, kPrimaryDark],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const LinearGradient kAccentGradient = LinearGradient(
  colors: [Color(0xFFFF8A80), kAccentColor],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

const LinearGradient kSecondaryGradient = LinearGradient(
  colors: [Color(0xFF4FC3F7), kSecondaryColor],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);