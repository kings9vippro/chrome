#include "ChromeAutoMixPlanner.hpp"
#include <algorithm>
#include <cmath>
namespace chrome::audio {
namespace {
bool positive(double x) noexcept { return std::isfinite(x) && x>0; }
double clamp(double x,double lo,double hi,double fallback) noexcept { return std::isfinite(x)?std::clamp(x,lo,hi):fallback; }
double nextBeat(double t,double bpm,double offset) noexcept {
 if(!positive(bpm)) return t; const double beat=60.0/bpm;
 const double phase=std::fmod(std::max(0.0,t-offset),beat);
 return t+(phase<1e-6?0.0:beat-phase);
}
}
AutoMixPlan AutoMixPlanner::makePlan(const TrackTiming& out,const TrackTiming& in,const AutoMixOptions& opt) noexcept {
 AutoMixPlan p{};
 if(!positive(out.durationSeconds)||!positive(in.durationSeconds)) return p;
 const double lo=clamp(opt.minimumFadeSeconds,0.5,30,4);
 const double hi=clamp(opt.maximumFadeSeconds,lo,30,12);
 const double target=clamp(opt.targetFadeSeconds,lo,hi,8);
 const double tempoLimit=clamp(opt.maximumTempoRatio,1,2,1.12);
 const double cue=positive(out.outroStartSeconds)?std::clamp(out.outroStartSeconds,0.0,out.durationSeconds):std::max(0.0,out.durationSeconds-target);
 const double intro=std::clamp(std::max(0.0,in.introEndSeconds),0.0,in.durationSeconds);
 double fade=std::min(target,std::max(0.0,out.durationSeconds-cue));
 if(fade<lo) fade=std::min(hi,std::min(out.durationSeconds,in.durationSeconds));
 if(fade<1e-6) return p;
 double ratio=1;
 if(positive(out.bpm)&&positive(in.bpm)){ ratio=in.bpm/out.bpm; if(ratio>tempoLimit||ratio<1.0/tempoLimit) return p; }
 double start=cue;
 if(opt.alignToBeat&&positive(out.bpm)){ start=nextBeat(start,out.bpm,out.beatOffsetSeconds); if(start+fade>out.durationSeconds) start=std::max(0.0,out.durationSeconds-fade); }
 p.valid=true; p.outgoingStartSeconds=start; p.incomingStartSeconds=intro; p.durationSeconds=fade; p.incomingTempoRatio=ratio;
 p.energyDelta=std::clamp(in.energy,0.0,1.0)-std::clamp(out.energy,0.0,1.0); return p;
}
}
