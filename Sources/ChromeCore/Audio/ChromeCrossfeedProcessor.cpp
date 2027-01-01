#include "ChromeCrossfeedProcessor.hpp"

#include <climits>

namespace chrome::audio {

CrossfeedProcessor::~CrossfeedProcessor() {
    if (state_) {
        bs2b_close(state_);
        state_ = nullptr;
    }
}

bool CrossfeedProcessor::configure(std::uint32_t sampleRate, int cutoffHz, int feedDbTenths) {
    if (sampleRate < BS2B_MINSRATE || sampleRate > BS2B_MAXSRATE ||
        cutoffHz < BS2B_MINFCUT || cutoffHz > BS2B_MAXFCUT ||
        feedDbTenths < BS2B_MINFEED || feedDbTenths > BS2B_MAXFEED) {
        return false;
    }

    if (!state_) {
        state_ = bs2b_open();
        if (!state_) return false;
    }

    bs2b_set_srate(state_, sampleRate);
    bs2b_set_level(state_, static_cast<std::uint32_t>(cutoffHz) |
        (static_cast<std::uint32_t>(feedDbTenths) << 16));
    return true;
}

bool CrossfeedProcessor::process(float* interleavedStereo, std::size_t frames) noexcept {
    if (frames == 0) return true;
    if (!interleavedStereo || frames > static_cast<std::size_t>(INT_MAX)) return false;
    // Do not pass an uninitialized bs2b state into the DSP library.
    if (!state_) return false;
    if (!enabled_) return true;

    bs2b_cross_feed_f(state_, interleavedStereo, static_cast<int>(frames));
    return true;
}

} // namespace chrome::audio
