import { describe, expect, it, beforeAll } from '@ohos/hypium'
import { SkillService, SkillInfo } from '../services/SkillService'
import common from '@ohos.app.ability.common'

export default function skillServiceTest() {
  describe('SkillService', () => {
    let skillService: SkillService
    let mockContext: common.UIAbilityContext

    beforeAll(() => {
      mockContext = getContext(this) as common.UIAbilityContext
      skillService = new SkillService(mockContext)
    })

    it('should initialize without errors', async () => {
      await skillService.initialize()
      const skills = await skillService.getAllSkills()
      expect(skills).toBeDefined()
    })

    it('should validate skill names correctly', () => {
      const validNames = [
        'my-skill',
        'test-skill-123',
        'abc',
        'skill-name'
      ]

      const invalidNames = [
        'My-Skill',
        'skill_name',
        'skill--name',
        '-skill',
        'skill-',
        'skill name',
        ''
      ]

      validNames.forEach(name => {
        const regex = new RegExp('^[a-z0-9]+(-[a-z0-9]+)*$')
        expect(regex.test(name)).assertTrue()
      })

      invalidNames.forEach(name => {
        const regex = new RegExp('^[a-z0-9]+(-[a-z0-9]+)*$')
        expect(regex.test(name)).assertFalse()
      })
    })

    it('should return empty array when no skills found', async () => {
      SkillService.clear()
      const skills = await skillService.getAllSkills()
      expect(skills.length).assertEqual(0)
    })

    it('should return undefined for non-existent skill', async () => {
      const skill = await skillService.getSkill('non-existent-skill')
      expect(skill).assertUndefined()
    })

    it('should return null content for non-existent skill', async () => {
      const content = await skillService.getSkillContent('non-existent-skill')
      expect(content).assertNull()
    })
  })
}
