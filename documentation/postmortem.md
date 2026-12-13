# AI Collaboration Reflection: Research Workflow Task Evaluation

*Evaluation of 15 research workflow tasks populated with prompt-log metrics (250+ total prompts, 29 re-prompts/corrections, 24 first-try checkpoint failures, 7 user-caught assistant errors, and 17 rollbacks)*

## 1. Brainstorming research questions

**Rating:** Useful with supervision

**Evidence:**

**Prompts: 17\| Re-asked/corrected: 6 \| Checkpoints failed: 4 \| User catches: 0 \| Sent back: 3**

**Entry 12 (Nov 18)**

**What you asked:** before this, you asked "who should I compare and what time should I compare" and "why not measure 16–17 drivers before and after the law?"

**What came back:** a long answer with four comparison groups (16–17, 25–64, 20–24, and the same teens on weekends and summer), an excluded 18–19 group, four time periods including a 2021–22 check year, and four separate hour windows.

**What happened next:** you said you were confused. I cut it down to one 2×2 table with four boxes (teens vs. adults, before vs. after, school-day mornings only) and moved weekends and afternoons to "optional extras." You then asked what the overall question was, which I answered in one sentence.

These come from earlier chats previous to when the repository was created

**What I had to supply or catch:**

I had to catch issues with the time frame and age groups of the study and supply Claude with where I wanted this project to go which had so many different factors to decide. Claude helped me by giving me choices and I made the decisions for how to frame the project. I had to tell Claude not to use COVID years in the before and after window it didn’t’ catch on its own that those years shouldn’t be included.

## 2. Refining the problem statements

**Rating:** Strong partner

**Evidence:**

**6 prompts \| 0 re-asked/corrected \| 1 checkpoint failed on 1st try \| 0 user catches \| 0 sent back**

**Entry 1 (Dec 7)  
What you asked:** "…is there any way to rewrite the 3 problem statements to remove these problems and avoid doing further merges of the data"  
**What came back:** Proposed share-based statements (teen share of morning-crash drivers) that need no outside data; checked row counts (2,605 and 1,055 county-months).  
**What happened next:** In Entry 2 you checked them against the course checklist, listing four wording gaps, and in Entry 3 you said "make these changes".

**What I had to supply or catch:**

I wanted to make sure that the problem statements were answerable within the data that I had already merged. The original question it provided was something where I would have to add a population column to put the numbers in percent of population which I didn’t want to do so I had to do multiple screenings to make sure the problem statements fit the data as is. I also had to check the rewritten statements against the course checklist and catch wording gaps like missing units and exact dates before having Claude fix them.

## 3. Searching for data

**Rating:** Strong partner

Unique situation that I already had a data source and AI helped make sure it met the requirements of the project.

**Evidence:**

**Prompts: 5 \| Re-asked/corrected: 1 \| Checkpoints failed: 4\| User catches: 1 \| Sent back: 0**

*I did these steps and it came up with the data that was already going to use, so it would have reached the same conclusion that I already had. But in this step I started merging the data since just doing the checks on one county would make everything fail.*

**Entry 3 (Dec 2)**

**What you asked:** for the TIMS data from 9/1/2016 to 5/31/2025, downloaded and merged the same way as your Alameda and Alpine files.

**What came back:** I hadn't been told about a filter, so I queried Alpine with no filter and got 293 crashes. Your Alpine file has 188. I noticed the gap and tried to work out what you'd filtered on, by looking through the page's saved settings and your saved queries. I then started to download all 293 crashes so I could compare them with your file.

**What happened next:** you rejected that download and told me you'd used a Monday–Friday filter. Your file's day-of-week column was all Monday–Friday, which confirmed it. With the filter added, Alpine returned 188 crashes and Alameda 48,286, both exactly matching your files. Every county after that used the filter.

These come from earlier chats previous to when the repository was created

**What I had to supply or catch:**

I didn’t want to have to clean the data later if I could easily filter it in the website. I showed Claude how I on my own did one merge and I just wanted it to copy that. Once it understood, it was a good partner. I specifically had to catch that it initially queried Alpine County without my Monday–Friday day-of-week filter.

## 4. Checking data viability

**Rating:** Strong partner

**Evidence:**

**7 prompts \| 1 re-asked/corrected \| 1 checkpoint failed on 1st try \| 0 user catches \| 0 sent back**

**Entry 8 (Dec 7)  
What you asked:** "write out the concern for privacy and ethics in detail in teh word doc"  
**What came back:** Added a detailed privacy section to the scorecard.  
**What happened next:** In Entry 9 you said "no just put the resolution for concern don't write a whole other section", moving the six-step resolution into the privacy row only.

**What I had to supply or catch:**

I wanted to better understand what it was flagging with data and privacy issues because the data is publicly available so there shouldn’t be any concerns in my opinion so I wanted the AI to explain what error it was finding with me using the data as is. Once it explained the risks around coordinates and officer IDs, I also had to step in to keep the scorecard concise by telling it not to write out a whole separate privacy section and instead put the six-step resolution directly inside the privacy row

## 5. Collecting data and recording provenance

**Rating:** Useful with supervision

**Evidence:**

**17 prompts \| 3 re-asked/corrected \| 1 checkpoint failed on 1st try \| 2 user catches \| 3 sent back**

**Entry 35 (Dec 7)  
What you asked:** "give me step by step instruction on how to run the script in r-studio"  
**What came back:** Provided step-by-step instructions to move the CSVs, set the working directory, and run source(…).  
**What happened next:** In Entry 36 you reported finishing; the check confirmed the provenance file was written and found the 58 CSVs were copied (not moved) into data/raw.

**What I had to supply or catch:**

The date filter was something that I had to catch because it was doing the merge without the filter which would lead to more cleaning later on. I also had to supply it with the codebook and work with the AI to deal with missing fields.

## 6. Cleaning and preprocessing

**Rating:** Strong partner

**Evidence:**

**10 prompts \| 0 re-asked/corrected \| 2 checkpoints failed on 1st try \| 0 user catches \| 1 sent back**

**Entry 50 (Dec 8)  
What you asked:** "are any of these columns remotely relevant to my analysis"  
**What came back:** None of the 14 failing columns is used by the proposal.  
**What happened next:** You said "you have my okay to drop them."

**What I had to supply or catch:**

I was concerned that the cleaning it was proposing was going to get rid of columns that I needed so I was very careful with each cleaning step that it proposed and didn’t agree with a lot of them.

## 7. Building the codebook

**Rating:** Strong partner

**Evidence:**

**3 prompts \| 0 re-asked/corrected \| 1 checkpoint failed on 1st try \| 0 user catches \| 0 sent back**

**Entry 128 (Dec 9)  
What you asked:** "approve them"  
**What came back:** The codebook was regenerated with 142 rows for 142 columns, and validation passed 129 of 129.  
**What happened next:** You asked "is everything update throughout." CLAUDE.md, the model plan, the interactive plan and the README still described the old models, so they were updated.

**What I had to supply or catch:**

One thing that was super helpful that I did was with any errors that Claude found after I asked it to double check things I would ask it to walk me through step by step to fix the errors then I would check to make sure it was consistent throughout. For example, I had to review and approve the 29 labels for the project-created variables that weren't in the SWITRS dictionary, and when I changed my models later on, I caught that CLAUDE.md, the model plan, and the README were still describing the old county-month setup so I had Claude update them everywhere.

## 8. Exploratory analysis

**Rating:** Strong partner

**Evidence:**

**13 prompts \| 1 re-asked/corrected \| 1 checkpoint failed on 1st try \| 0 user catches \| 1 sent back**

**Entry 58a (Dec 8)  
What you asked:** "should the window i am looking at be up to 8:30 and not 9"  
**What came back:** The trade-offs, and a suggestion to keep 6:00-8:59 as the main window with an early/late split as a check.  
**What happened next:** The hour-by-hour figure (Figure 13) was built later that day, finding that the teen peak moved from 7 to 8 a.m.

**What I had to supply or catch:**

I always tried to find gaps and understand why Claude was using certain number so a lot of my prompting was to fix and adjust minor things. With the time window I wondered since school can’t start before 8:30 should the cutoff be 8:30 and Claude provided evidence for and against that idea.

## 9. Prototyping the visualizations

**Rating:** Left more to be desired

Definitely one of the more frustrating sections to complete

**Evidence:**

**49 prompts \| 6 re-asked/corrected \| 3 checkpoints failed on 1st try \| 1 user catch \| 1 sent back**

**Entry 154 (Dec 10)  
What you asked:** "those are way too big the first version is what i want"  
**What came back:** The dot sizes put back exactly; the image was pixel-identical to the earlier version.  
**What happened next:** You asked about adding color; after seeing a preview, you said "never mind that makes it way more confusing."

**What I had to supply or catch:**

Claude generated graphs that looked very cluttered or it wasn’t exactly what I had in mind so I made a lot of changes and had many different versions of the graphs. I had to keep checking that each graph met with the standards of the project. It was a long process of build, let me look through it in detail, revise, and check against the guidelines. I ended up building 8 graphs I think for this section and condensed it down for the report but this was just a very time consuming process with Claude.

## 10. The interactive HTML report

**Rating:** Useful with supervision

**Evidence:**

**21 prompts \| 2 re-asked/corrected \| 2 checkpoints failed on 1st try \| 1 user catch \| 2 sent back**

**Entry 242 (Dec 13)  
What you asked:** "when i click pdf report local copy it give me a 404 error"  
**What came back:** Explained the cause (GitHub Pages only publishes docs/); you chose to copy the PDF into docs/.  
**What happened next:** You reported still getting the 404 (unlogged message), and Entry 243 confirmed all 80 links on the published page were working.

**What I had to supply or catch:**

With this step the hardest part was Claude can run and build this html but I still had to go through and read and check everything. I do trust Claude but I am very through so I trust myself checking things more. This was just time consuming. I had to tell Claude to scrap its first version of the interactive explorer because it didn't actually let the user check hour-by-hour timing shifts across counties and severities, and after we pushed the page live to GitHub Pages, I caught a 404 error on the local PDF report link.

## 11. Regression models

**Rating:** Left more to be desired

I had a different idea than Claude did about the best way to do this. I wanted to run it as a panel and Claude wanted it to be pooled and ultimately convinced me to do that for this report although I’m not sure that is right.

**Evidence:**

**43 prompts \| 4 re-asked/corrected \| 5 checkpoints failed on 1st try \| 0 user catches \| 3 sent back**

**Entry 117 (Dec 9)  
What you asked:** "am i allowed to use weights"  
**What came back:** Under CLAUDE.md, no; the proposal and CLAUDE.md disagree on this.  
**What happened next:** You asked how to improve the model without weights; rows became county-school-years, and R-squared went from 0.018 to 0.277.

**What I had to supply or catch:**

I think my econometrics class made me question a lot of decisions Claude was making so there was a lot of back and forth. The residuals were heteroskeastic and other things I was picking up that are probably outside of the scope of this class but it was bothering me so I had Claude run the regression different ways just for my own curiosity but I had it put into the report the original way that it did it because it claimed that aligned with this class best.

## 12. Version control and GitHub

**Rating:** Useful with supervision

**Evidence:**

**21 prompts \| 2 re-asked/corrected \| 3 checkpoints failed on 1st try \| 1 user catch \| 0 sent back**

**Entry 30 (Dec 7)  
What you asked:** "do the commits override previous files adn writing or create new files?"  
**What came back:** A commit saves the new version of each changed file while Git keeps every earlier version in the history.  
**What happened next:** You asked whether data_provenance.md was on GitHub, catching that it wasn't pushed yet.

**What I had to supply or catch:**

I just constantly checked that the GitHub was updated and catch what wasn’t being pushed. Because the workspace couldn't authenticate to GitHub directly, I had to download GitHub Desktop, handle all the pushes myself, and check what files were actually in the repository which is how I caught that data_provenance.md hadn't been pushed yet

## 13. The replication package

**Rating:** Strong partner

**Evidence:**

**4 prompts \| 0 re-asked/corrected \| 2 checkpoints failed on 1st try \| 0 user catches \| 0 sent back**

**Entry 163 (Dec 10)  
What you asked:** "I want proof that the repository reproduces my results by itself."  
**What came back:** The master script stopped at once with 0 of 58 county files; listed the problems without fixing them, and after you chose option A, 82 of 82 outputs matched.  
**What happened next:** Your checkpoint check found six README problems, and you chose to fix problems 3 to 6.

**What I had to supply or catch:**

This was very straightforward with Claude. I had things organized correctly so this was an easy step.

## 14. The static report in LaTeX

**Rating:** Left more to be desired

**Evidence:**

**54 prompts \| 10 re-asked/corrected \| 2 checkpoints failed on 1st try \| 2 user catches \| 6 sent back**

**Entry 193 (Dec 12)  
What you asked:** "The figures need to follow the section of text that they are being talked about they don't currently"  
**What came back:** Every figure printed right after its text, with the side effect that where a figure doesn't fit at the bottom of a page, the rest of that page stays blank.  
**What happened next:** You said "it leaves so much empty space."

**Entry 235 (Dec 13)**

**What you asked:** "can you change the overleaf?" You said you meant "the titles of my visualizations", and chose all four figures (2, 3, 8, 9) to match the web page.

**What came back:** I changed the four titles in the R scripts and copied the new figures into report/static. Chrome wasn't connected, so I opened your Overleaf project in the built-in browser, but it can't upload files from your computer.

**What happened next:** You said "the changes weren't made in overleaf after i hit recompile" and "that is not working is there another way i can do it." I proposed loading the figures into Overleaf from GitHub, which needed a commit and a push from you first.

**What I had to supply or catch:**

The way the report was being generated put the graphs not near the text that was talking about them and was leaving so much blank space between graphs where it would just be a graph on a page when way more information could have fix on that page. I also wanted to update a graph after it was in Overleaf and spent an hour trying but ended up leaving it as is because it was creating so many other issues.

## 15. Preparing the presentation

**Rating:** *N/A*

**Evidence:**

**Prompts: No record \| Re-asked/corrected: No record \| Checkpoints failed: No record \| User catches: No record \| Sent back: No record**

**What I had to supply or catch:**

---

1.  The assistant was the strongest partner in any area where I had many options, because I could probe it about the pros and cons of each one and ultimately make the decision for myself. In the brainstorming and research phases, there were so many different ways that this project could go, so I had Claude give me the feasible options with pros and cons, and then I would decide. It was helpful in this same way with the data-cleaning steps. Claude can generate a lot of ideas, and I can decide which are appropriate and which are not.

2.  I just asked Claude how long it thinks I have spent on this project, and its estimate was 21–32 hours, with the most time spent on prototyping the visualizations and making my revisions to the report. I think what was frustrating was the back-and-forth when I didn’t agree with what it was doing or when it wasn’t understanding what I wanted to accomplish. I knew in my mind what I wanted it to do, and it’s probably partly my fault due to poor prompting, which led to a lot of revisions and double-checking. If I had just blindly accepted what AI did, I wouldn’t have run into this issue, but I am a very thorough person. Also, a lot of time was spent making sure my work met the checklists and requirements, and since I made so many revisions, I was constantly checking..

3.  I think the biggest mistake that I caught was it wanted to use children not in the 16-18 age group as the group of study for looking at high school teens. Since this is the foundation of what I looked at the wider range that it wanted to use wasn’t appropriate and would have changed the result and been not what I was looking for. One mistake that I nearly missed was in calculating before-period rows, the baseline averaged in the row's own month, so the target was partly inside its own predictor which would overinflate the “correctness” since it is using part of itself as the predictor.

4.  **Prompt:** "no just put the resolution for concern don't write a whole other section"

    **Logged result:** "Removed the section; put a detailed six-step resolution in the privacy row only."

    **Late: entry 199 (Dec 12)**

    **Prompt:** "delete this: This report's descriptive answer already speaks to the objective: the share moved by -0.09 points. Testing the constraints, and attributing any change to the law, needs the data above."

    **Logged result:** "Deleted those two sentences from the end of section 8.2. Compiled with no errors."

    Both of these prompts are me fixing things that I wanted changed. I think being as specific as possible and literally copy and pasting the section into the prompt made it more obvious what should be changed and how. I came to learn that AI isn’t always going to understand exactly what I want so taking time to write a thorough prompt is more worthwhile than having to continuously prompt it.

5.  I am confident that I could run the regression on my own in Stata since I learned how to do that in Econometrics. I had an advantage because I already knew what I wanted to do for this project and already had my data, so I can say that those steps could be done without an assistant. However, I think rebuilding the visualizations without AI writing the code would be difficult since using AI is how we learned to do it in class. I also think compiling the report in Overleaf and rebuilding it into an HTML version was simplified by AI and is the best approach; I would not have been able to do that on my own unless I had very detailed instructions. Even though there were already human elements to this project—like writing the interpretations of the results, graphs, and report content—these should always be left for a person to do. You can also never replace a person auditing their own report to make sure AI didn’t invent or mess things up.

6.  I would start this project as soon as you can because it is very time-consuming and tedious. Pick a topic you genuinely find interesting, because it makes seeing and writing about the results much more engaging. It would also be helpful to keep a separate document with your problem statements, your audience, and definitions like what one row of data represents, because the prompt cards will have you fill in those blanks, and it is good to consistently feed it the same information so everything remains uniform.
