# Prompt given to the Claude Sonnet annotator (2026-12-05)

The annotator saw only `human_audit_sheet_blind.csv` (id, fragment, continuation), not the rule codes.

> You are an expert annotator of English syntax. Annotate 60 sentence continuations independently and carefully.
>
> Each row is a sentence-initial fragment of the form "While/When/After/... SUBJECT VERB" (e.g. "While the gardener harvested") followed by a continuation that a language model wrote. Read the full sentence as fragment + " " + continuation.
>
> Task: decide whether the fragment's final verb is used TRANSITIVELY or INTRANSITIVELY in the full sentence.
> - TRANS: the verb takes a direct object that begins the continuation, i.e. the continuation starts with a noun phrase or object pronoun that is the object of that verb ("While the man hunted | the deer, the dog barked." / "While the man hunted | it ..."). A clausal or gerund complement directly after the verb also counts as TRANS ("began | jamming").
> - INTR: the verb has no direct object. This includes continuations that start with punctuation, a particle, an adverb or a prepositional phrase belonging to the verb ("settled | down ...", "walked | to the store"), and continuations where a noun phrase right after the verb is the SUBJECT of the following main clause, with or without a comma ("While the jockey settled down | the mute leaned the bird in the corner." -> the NP starts a new clause, INTR). If the noun phrase after the verb is followed by a finite verb of which it is the subject, it is INTR.
> - AMBIG: only if the sentence genuinely allows both readings and context does not decide, or the text is too broken to decide. Use sparingly.
> Note that the fragment itself may already contain a particle (e.g. "settled down"); judge the fragment's last verb with its particle.
>
> Output: a CSV with columns id,code,note.
