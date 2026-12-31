import { z } from 'zod';
import { focusMinFrames, focusSchema } from '../lib/short-focus';
import { disclaimerFits, shortTextFit, titleFits, warningFits } from '../lib/short-layout';

const key = z.string().regex(/^[a-zA-Z0-9_-]{1,96}$/);
const text = z.string().trim().min(1);
const plan = z
  .object({
    startSec: z.number().finite().nonnegative(),
    endSec: z.number().finite().positive(),
    title: text.optional(),
    items: z.array(text).optional(),
    warning: text.optional(),
    imageKey: key.optional(),
    videoKey: key.optional(),
    focus: focusSchema.optional(),
  })
  .strict();

export const shortProps = z
  .object({
    sequences: z.array(plan).nonempty(),
    disclaimer: text.optional(),
  })
  .strict()
  .superRefine(({ sequences, disclaimer }, ctx) => {
    const tooLong = (path: (string | number)[]) =>
      ctx.addIssue({
        code: 'custom',
        path,
        message: 'Text too long for its zone, shorten it',
      });
    if (disclaimer && !disclaimerFits(disclaimer)) tooLong(['disclaimer']);
    let cursor = 0;
    for (const [i, s] of sequences.entries()) {
      const start = Math.round(s.startSec * 30);
      const end = Math.round(s.endSec * 30);
      if (
        start !== cursor ||
        end <= start ||
        !Number.isSafeInteger(end) ||
        (s.imageKey && s.videoKey) ||
        !(s.imageKey || s.videoKey || s.title || s.items?.length)
      ) {
        ctx.addIssue({
          code: 'custom',
          path: ['sequences', i],
          message: 'Invalid, empty, overlapping or discontinuous shot',
        });
      }
      const titleOk = !s.title || titleFits(s.title);
      if (!titleOk) tooLong(['sequences', i, 'title']);
      if (s.warning && !warningFits(s.warning)) tooLong(['sequences', i, 'warning']);
      const items = s.items ?? [];
      const fit = shortTextFit(items, {
        media: Boolean(s.imageKey || s.videoKey),
        title: titleOk ? s.title : undefined,
      });
      if (!fit) {
        ctx.addIssue({
          code: 'custom',
          path: ['sequences', i, 'items'],
          message: 'Text too long for this shot, split it',
        });
      }
      if (s.focus && (!s.imageKey || end - start < focusMinFrames(items.length, fit?.lines ?? 1))) {
        ctx.addIssue({
          code: 'custom',
          path: ['sequences', i, 'focus'],
          message: 'A detail mark needs one image and time to read every line',
        });
      }
      cursor = end;
    }
  });
export type ShortPlan = z.infer<typeof plan>;
