import Eagle

public class SpeakerProfiler{
    
    let accessKey: String = "${ACCESS_KEY}"

    do {
        let eagleProfiler = try EagleProfiler(accessKey: accessKey)
    } catch { 

    }

    func get_next_enroll_audio_data() -> [Int16] {
        // ...
    }

    do {
        var percentage = 0.0
        var feedback: EagleProfilerEnrollFeedback?
        while (percentage < 100.0) {
            (percentage, feedback) = try eagleProfiler.enroll(pcm: get_next_enroll_audio_data())
        }} 
        catch {

         }
    let speakerProfile = try eagleProfiler.export()
    
    eagleProfiler.delete();
}