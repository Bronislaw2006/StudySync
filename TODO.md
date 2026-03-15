# StudySync Performance Optimization TODO

## Plan Status: ✅ Approved by user

**Breakdown into logical steps:**

### Phase 1: Provider & Caching Setup
- [x] 1. Create `lib/core/providers/dashboard_provider.dart` - Cache stats/announcements with Provider
- [x] 2. Update `lib/app.dart` - Add DashboardProvider to MultiProvider

### Phase 2: Core Screen Optimizations  
- [x] 3. Optimize `lib/features/dashboard/dashboard_screen.dart` - Replace setState with Consumer/FutureBuilder
- [ ] 4. Optimize `lib/features/dashboard/main_navigation.dart` - Use ValueNotifier for navigation state
- [ ] 5. Optimize `lib/features/tests/test_runner_screen.dart` - ValueNotifier for timer/answers

### Phase 3: Service & Config Updates
- [ ] 6. Update `lib/services/firebase_service.dart` - Add .limit(50) to all queries
- [ ] 7. Update `pubspec.yaml` - Add cached_network_image, optimize deps
- [ ] 8. Update `android/app/build.gradle.kts` - Enable R8/shrinkResources

### Phase 4: Additional Screens
- [ ] 9. Optimize `lib/features/notifications/notifications_screen.dart` - ValueNotifier
- [ ] 10. Optimize `lib/features/groups/groups_screen.dart` & others with setState

### Phase 5: Testing & Cleanup
- [ ] 11. Run `flutter clean && flutter pub get`
- [ ] 12. Test with `flutter run --profile` on emulator
- [ ] 13. Profile with DevTools, fix remaining issues
- [ ] 14. Mark complete: `attempt_completion`

**Current Progress: Starting Phase 1...**

