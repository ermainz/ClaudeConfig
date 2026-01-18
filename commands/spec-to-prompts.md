Draft a detailed, step-by-step blueprint for building the spec that is in the file $ARGUMENTS/spec.md. Then, once you have a solid plan, break it down into small, iterative chunks that build on each other. Look at these chunks and then go another round to break them into small steps. Review the results and make sure that the steps are small enough to be implemented safely, but big enough to move the project forward. Iterate until you feel that the steps are right sized for this project.

From here you should have the foundation to provide a series of prompts for a code-generation LLM that will implement each step. Prioritize best practices, and incremental progress, ensuring no big jumps in complexity at any stage. Make sure that each prompt builds on the previous prompts, and ends with wiring things together. There should be no hanging or orphaned code that isn't integrated into a previous step.

Make sure and separate each prompt section. Use markdown. Each prompt should be tagged as text using code tags. The goal is to output prompts, but context, etc is important as well.

In the finalized list of prompts, which is intended to be run, be sure to number each prompt and include a markdown checkbox next to each prompt to be checked off after the corresponding prompt is run.

Output this final list of prompts into a new file $ARGUMENTS/prompts.md.
