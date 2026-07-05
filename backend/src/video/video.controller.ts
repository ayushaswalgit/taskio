import { Body, Controller, Post, Req } from '@nestjs/common';
import type { Request } from 'express';
import { GenerateVideoDto } from './dto/generate-video.dto';
import { VideoService } from './video.service';

@Controller('video')
export class VideoController {
  constructor(private readonly videoService: VideoService) {}

  @Post('generate')
  async generate(@Body() dto: GenerateVideoDto, @Req() req: Request) {
    const fileName = await this.videoService.createVideoFromImageUrls(dto.image);

    const proto =
      (req.headers['x-forwarded-proto'] as string)?.split(',')[0]?.trim() ??
      req.protocol;
    const host = req.get('host') ?? 'localhost';

    const videoPath = `${proto}://${host}/videos/${fileName}`;

    return {
      message: 'Video generated successfully',
      videoPath,
    };
  }
}
