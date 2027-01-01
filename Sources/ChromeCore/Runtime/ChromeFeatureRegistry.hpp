#pragma once
#include <cstdint>
namespace chrome::runtime {
enum class Feature : std::uint8_t { GlassInterface, AutoMixPlanner, AudioDiagnostics, SharedPreferences, Count };
class FeatureRegistry final {
public:
 constexpr FeatureRegistry() noexcept : enabled_{true,true,true,true} {}
 constexpr bool isEnabled(Feature f) const noexcept { auto i=static_cast<std::uint8_t>(f); return i<static_cast<std::uint8_t>(Feature::Count)&&enabled_[i]; }
 constexpr void setEnabled(Feature f,bool value) noexcept { auto i=static_cast<std::uint8_t>(f); if(i<static_cast<std::uint8_t>(Feature::Count)) enabled_[i]=value; }
private: bool enabled_[static_cast<std::uint8_t>(Feature::Count)];
};
}
