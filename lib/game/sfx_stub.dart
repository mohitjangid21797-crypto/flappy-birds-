void playWebSfx(String soundName, [double pitch = 1.0]) {
  // No-op on non-web platforms; native MethodChannel handles mobile audio.
}

void setWebMuted(bool muted) {}

void setWebPaused(bool paused) {}

void startWebBgm() {}

void stopWebBgm() {}

int? readWebBestScore() => null;

void writeWebBestScore(int score) {}

int? readWebTotalHearts() => null;

void writeWebTotalHearts(int hearts) {}

String? readWebSelectedMap() => null;

void writeWebSelectedMap(String mapId) {}

String? readWebDifficulty() => null;

void writeWebDifficulty(String difficulty) {}

String? readWebDailyStorage() => null;

void writeWebDailyStorage(String json) {}

String? readWebSelectedBird() => null;

void writeWebSelectedBird(String birdId) {}

int? readWebSpentHearts() => null;

void writeWebSpentHearts(int hearts) {}

String? readWebPurchasedBirds() => null;

void writeWebPurchasedBirds(String json) {}

String? readWebSelectedPremiumBird() => null;

void writeWebSelectedPremiumBird(String skinId) {}

String? readWebBirdUpgrades() => null;

void writeWebBirdUpgrades(String json) {}

int? readWebGoldenHearts() => null;

void writeWebGoldenHearts(int hearts) {}

int? readWebDiamonds() => null;

void writeWebDiamonds(int diamonds) {}

int? readWebTotalPillars() => null;

void writeWebTotalPillars(int pillars) {}

String? readWebUnlockedMaps() => null;

void writeWebUnlockedMaps(String json) {}

String? readWebAchievements() => null;

void writeWebAchievements(String json) {}

int? readWebLastHeartsRemaining() => null;

void writeWebLastHeartsRemaining(int hearts) {}
