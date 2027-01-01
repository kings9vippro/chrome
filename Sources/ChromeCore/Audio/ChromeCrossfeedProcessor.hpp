#pragma once

#include <cstddef>
#include <cstdint>

#include "../../../vendor/audio-dsp/bs2b/src/bs2b.h"

namespace chrome::audio {

class CrossfeedProcessor final {
public:
    CrossfeedProcessor() = default;
    ~CrossfeedProcessor();

    CrossfeedProcessor(const CrossfeedProcessor&) = delete;
    CrossfeedProcessor& operator=(const CrossfeedProcessor&) = delete;

    bool configure(std::uint32_t sampleRate, int cutoffHz = 700, int feedDbTenths = 45);
    void setEnabled(bool enabled) noexcept { enabled_ = enabled; }
    bool isEnabled() const noexcept { return enabled_ && state_ != nullptr; }

    // Processes interleaved stereo float PCM in-place. Returns false for invalid input.
    bool process(float* interleavedStereo, std::size_t frames) noexcept;

private:
    t_bs2bdp state_ = nullptr;
    bool enabled_ = true;
};

} // namespace chrome::audio
