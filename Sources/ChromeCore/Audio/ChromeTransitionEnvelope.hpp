#pragma once

namespace chrome::audio {

enum class TransitionCurve {
    Linear,
    EqualPower,
    SmoothStep
};

struct TransitionGains {
    double outgoing = 1.0;
    double incoming = 0.0;
};

// Stateless, allocation-free transition envelope for stereo mix automation.
// Progress is normalized to [0, 1]; non-finite values safely resolve to silence-in.
class TransitionEnvelope final {
public:
    static TransitionGains gains(double progress, TransitionCurve curve) noexcept;
};

} // namespace chrome::audio
