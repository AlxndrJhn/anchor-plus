import { IsString, IsOptional, IsNotEmpty, IsUUID } from 'class-validator';

export class CreateTagDto {
  /** Chosen by a client that made the tag offline; sending it again is safe. */
  @IsUUID()
  @IsOptional()
  id?: string;

  @IsString()
  @IsNotEmpty()
  name: string;

  @IsString()
  @IsOptional()
  color?: string;
}
