import {
  BadRequestException,
  HttpException,
  Injectable,
  InternalServerErrorException,
  Logger,
  OnModuleInit,
} from '@nestjs/common';
import axios from 'axios';
import { execFile } from 'child_process';
import { randomUUID } from 'crypto';
import * as fs from 'fs/promises';
import { tmpdir } from 'os';
import * as path from 'path';
import { promisify } from 'util';

const execFileAsync = promisify(execFile);

/** Display time for each image in seconds. */
const SECONDS_PER_IMAGE = 2;

@Injectable()
export class VideoService implements OnModuleInit {
  private readonly logger = new Logger(VideoService.name);

  private storageDir = '';

  async onModuleInit(): Promise<void> {
    this.storageDir = path.join(process.cwd(), 'storage', 'videos');
    await fs.mkdir(this.storageDir, { recursive: true });
  }

  /**
   * Downloads images, builds an FFmpeg concat slideshow, writes an MP4 under `storage/videos`.
   * @returns Filename (e.g. `a1b2.mp4`) served at `/videos/<filename>`.
   */
  async createVideoFromImageUrls(urls: string[]): Promise<string> {
    if (!urls.length) {
      throw new BadRequestException('No image URLs provided.');
    }

    const workDir = await fs.mkdtemp(path.join(tmpdir(), 'ff-slideshow-'));
    try {
      const imagePaths = await this.downloadImages(urls, workDir);
      const concatPath = path.join(workDir, 'slideshow.ffconcat');
      await this.writeConcatFile(imagePaths, concatPath);
      const rawOut = path.join(workDir, 'out.mp4');
      await this.runFfmpeg(concatPath, rawOut);

      const fileName = `${randomUUID()}.mp4`;
      const dest = path.join(this.storageDir, fileName);
      await fs.copyFile(rawOut, dest);

      return fileName;
    } catch (err) {
      if (err instanceof HttpException) {
        throw err;
      }
      const message =
        err instanceof Error ? err.message : 'Video generation failed.';
      this.logger.error(message, err instanceof Error ? err.stack : undefined);
      throw new InternalServerErrorException(message);
    } finally {
      await fs.rm(workDir, { recursive: true, force: true }).catch(() => {
        /* ignore cleanup errors */
      });
    }
  }

  private async downloadImages(urls: string[], workDir: string): Promise<string[]> {
    const paths: string[] = [];

    for (let i = 0; i < urls.length; i++) {
      const url = urls[i];
      try {
        const response = await axios.get<ArrayBuffer>(url, {
          responseType: 'arraybuffer',
          timeout: 120_000,
          maxContentLength: 50 * 1024 * 1024,
          maxBodyLength: 50 * 1024 * 1024,
          validateStatus: (s) => s >= 200 && s < 300,
        });

        const ext = this.resolveExtension(url, response.headers['content-type']);
        const filePath = path.join(workDir, `${String(i).padStart(4, '0')}${ext}`);
        await fs.writeFile(filePath, Buffer.from(response.data));
        paths.push(filePath);
      } catch (e) {
        const msg =
          axios.isAxiosError(e) && e.response?.status
            ? `Failed to download image (${e.response.status}): ${url}`
            : `Failed to download image: ${url}`;
        throw new BadRequestException(msg);
      }
    }

    return paths;
  }

  private resolveExtension(imageUrl: string, contentType?: string): string {
    const fromMime: Record<string, string> = {
      'image/jpeg': '.jpg',
      'image/jpg': '.jpg',
      'image/png': '.png',
      'image/webp': '.webp',
      'image/gif': '.gif',
    };
    if (contentType) {
      const base = contentType.split(';')[0]?.trim().toLowerCase();
      if (base && fromMime[base]) return fromMime[base];
    }

    try {
      const pathname = new URL(imageUrl).pathname.toLowerCase();
      const match = pathname.match(/\.(jpg|jpeg|png|webp|gif)$/);
      if (match) {
        return match[1] === 'jpeg' ? '.jpg' : `.${match[1]}`;
      }
    } catch {
      /* invalid URL — fall through */
    }

    return '.jpg';
  }

  /**
   * FFmpeg concat demuxer format for timed image sequence.
   * @see https://ffmpeg.org/ffmpeg-formats.html#concat
   */
  private async writeConcatFile(imagePaths: string[], outPath: string): Promise<void> {
    const lines = ['ffconcat version 1.0'];

    for (let i = 0; i < imagePaths.length; i++) {
      const p = this.toConcatPath(imagePaths[i]);
      lines.push(`file '${p}'`);
      lines.push(`duration ${SECONDS_PER_IMAGE}`);
    }

    const last = this.toConcatPath(imagePaths[imagePaths.length - 1]);
    lines.push(`file '${last}'`);

    await fs.writeFile(outPath, lines.join('\n'), 'utf8');
  }

  /** Normalize path for concat file (forward slashes; escape single quotes). */
  private toConcatPath(absPath: string): string {
    const normalized = absPath.replace(/\\/g, '/').replace(/'/g, "'\\''");
    return normalized;
  }

  private async runFfmpeg(concatListPath: string, outputPath: string): Promise<void> {
    const concatArg = concatListPath.replace(/\\/g, '/');

    const args = [
      '-y',
      '-f',
      'concat',
      '-safe',
      '0',
      '-i',
      concatArg,
      '-vf',
      // Normalize mixed sizes + encode-friendly pixel format
      'scale=1280:-2:force_original_aspect_ratio=decrease,' +
        'pad=1280:720:(ow-iw)/2:(oh-ih)/2,format=yuv420p',
      '-c:v',
      'libx264',
      '-pix_fmt',
      'yuv420p',
      '-movflags',
      '+faststart',
      outputPath.replace(/\\/g, '/'),
    ];

    try {
      await execFileAsync('ffmpeg', args, {
        windowsHide: true,
        timeout: 600_000,
        maxBuffer: 20 * 1024 * 1024,
      });
    } catch (e) {
      const stderr =
        e && typeof e === 'object' && 'stderr' in e
          ? String((e as { stderr?: Buffer }).stderr ?? '')
          : '';
      throw new InternalServerErrorException(
        `FFmpeg failed.${stderr ? ` ${stderr.slice(-2000)}` : ''}`,
      );
    }
  }
}
