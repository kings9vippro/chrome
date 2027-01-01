#include "ChromeTransitionEnvelope.hpp"

#include <algorithm>
#include <cmath>

namespace chrome::audio {
namespace {
constexpr double kHalfPi = 1.57079632679489661923;

double normalizedProgress(double progress) noexcept {
    if (!std::isfinite(progress)) return 0.0;
    return std::clamp(progress, 0.0, 1.0);
}
} // namespace

TransitionGains TransitionEnvelope::gains(double progress, TransitionCurve curve) noexcept {
    const double t = normalizedProgress(progress);

    switch (curve) {
        case TransitionCurve::Linear:
            return {1.0 - t, t};

        case TransitionCurve::SmoothStep: {
            const double eased = t * t * (3.0 - 2.0 * t);
            return {1.0 - eased, eased};
        }

        case TransitionCurve::EqualPower:
        default:
            return {std::cos(kHalfPi * t), std::sin(kHalfPi * t)};
    }
}

} // namespace chrome::audio
