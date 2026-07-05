import { ArrayMinSize, IsArray, IsUrl } from 'class-validator';

export class GenerateVideoDto {
  /** Public image URLs (order is preserved in the output video). */
  @IsArray()
  @ArrayMinSize(1, { message: 'At least one image URL is required.' })
  @IsUrl({}, { each: true, message: 'Each image entry must be a valid URL.' })
  image!: string[];
}
