import 'reflect-metadata';
import assert from 'node:assert/strict';
import { ForbiddenException, UnauthorizedException, type ExecutionContext } from '@nestjs/common';
import { parsePhenikaaStudentId } from '../../utils/phenikaa-mssv';
import { SupabaseAuthGuard } from '../../common/guards/supabase-auth.guard';
import { OptionalSupabaseAuthGuard } from '../../common/guards/optional-supabase-auth.guard';
import { AdminGuard } from '../../common/guards/admin.guard';
import type { SupabaseService } from '../../config/supabase.service';

function createMockContext(headers: Record<string, string>, user?: unknown): {
  context: ExecutionContext;
  request: { headers: Record<string, string>; user?: unknown };
} {
  const request = { headers, user };
  const context = {
    switchToHttp: () => ({
      getRequest: () => request,
    }),
  } as unknown as ExecutionContext;
  return { context, request };
}

async function runTests() {
  console.log('Running T-05 Auth & QT-01/QT-02 Unit Tests...');

  // 1. QT-01 & QT-02: Phenikaa MSSV & Email Parser
  const k17 = parsePhenikaaStudentId('23010840@st.phenikaa-uni.edu.vn');
  assert.equal(k17.isValid, true);
  assert.equal(k17.studentId, '23010840');
  assert.equal(k17.cohort, 17);
  assert.equal(k17.cohortLabel, 'K17');
  assert.equal(k17.requiresFourSkills, true);

  const k18 = parsePhenikaaStudentId('24011234');
  assert.equal(k18.isValid, true);
  assert.equal(k18.cohort, 18);
  assert.equal(k18.requiresFourSkills, true);

  const k19 = parsePhenikaaStudentId('250100001234');
  assert.equal(k19.isValid, true);
  assert.equal(k19.cohort, 19);
  assert.equal(k19.requiresFourSkills, true);

  const k19WrongLen = parsePhenikaaStudentId('25011234');
  assert.equal(k19WrongLen.isValid, false);
  assert.equal(k19WrongLen.cohort, 19);

  const k16 = parsePhenikaaStudentId('22011234');
  assert.equal(k16.isValid, true);
  assert.equal(k16.cohort, 16);
  assert.equal(k16.requiresFourSkills, false);

  const k15Email = parsePhenikaaStudentId('21010999@st.phenikaa-uni.edu.vn');
  assert.equal(k15Email.isValid, true);
  assert.equal(k15Email.studentId, '21010999');
  assert.equal(k15Email.cohort, 15);
  assert.equal(k15Email.requiresFourSkills, false);

  const k16WrongLen = parsePhenikaaStudentId('220100001234');
  assert.equal(k16WrongLen.isValid, false);
  assert.equal(k16WrongLen.cohort, 16);
  assert.equal(k16WrongLen.requiresFourSkills, false);

  // 2. SupabaseAuthGuard: blocks missing/invalid token, attaches user on valid token
  const mockSupabaseService = {
    getAnonClient: () => ({
      auth: {
        getUser: async (token: string) => {
          if (token === 'valid-jwt') {
            return { data: { user: { id: 'user-1', email: '23010840@st.phenikaa-uni.edu.vn' } }, error: null };
          }
          return { data: { user: null }, error: new Error('Invalid JWT') };
        },
      },
    }),
    getAdminClient: () => ({
      from: () => ({
        select: () => ({
          eq: (_col: string, id: string) => ({
            single: async () => {
              if (id === 'admin-1') return { data: { role: 'admin' }, error: null };
              return { data: { role: 'student' }, error: null };
            },
          }),
        }),
      }),
    }),
  } as unknown as SupabaseService;

  const authGuard = new SupabaseAuthGuard(mockSupabaseService);

  await assert.rejects(
    () => authGuard.canActivate(createMockContext({}).context),
    UnauthorizedException,
  );

  await assert.rejects(
    () => authGuard.canActivate(createMockContext({ authorization: 'Bearer bad-jwt' }).context),
    UnauthorizedException,
  );

  const validCtx = createMockContext({ authorization: 'Bearer valid-jwt' });
  const allowed = await authGuard.canActivate(validCtx.context);
  assert.equal(allowed, true);
  assert.deepEqual(validCtx.request.user, {
    id: 'user-1',
    email: '23010840@st.phenikaa-uni.edu.vn',
  });

  // 3. OptionalSupabaseAuthGuard: allows guest without token
  const optionalGuard = new OptionalSupabaseAuthGuard(mockSupabaseService);
  const guestCtx = createMockContext({});
  assert.equal(await optionalGuard.canActivate(guestCtx.context), true);
  assert.equal(guestCtx.request.user, undefined);

  // 4. AdminGuard: rejects student (403), allows admin
  const adminGuard = new AdminGuard(mockSupabaseService);
  await assert.rejects(
    () => adminGuard.canActivate(createMockContext({}, { id: 'user-1' }).context),
    ForbiddenException,
  );
  assert.equal(
    await adminGuard.canActivate(createMockContext({}, { id: 'admin-1' }).context),
    true,
  );

  console.log('ALL T-05 UNIT TESTS PASSED!');
}

runTests().catch((err) => {
  console.error(err);
  process.exit(1);
});
